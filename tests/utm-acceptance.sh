#!/usr/bin/env bash
set -euo pipefail
umask 077

die() {
    printf '%s\n' "$*" >&2
    exit 2
}

usage() {
    cat <<'USAGE'
Usage from the clone's XFCE terminal:
  bash tests/utm-acceptance.sh start REPORT_DIR UTM_VERSION SNAPSHOT_NAME
  bash tests/utm-acceptance.sh finish REPORT_DIR
USAGE
}

case ${1:-} in
    start) [[ $# == 4 ]] || { usage >&2; exit 2; } ;;
    finish) [[ $# == 2 ]] || { usage >&2; exit 2; } ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
esac

phase=$1
report=$(realpath -m -- "$2")
state="${report}.state"
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source /etc/os-release
[[ $ID == debian && $VERSION_ID == 13 && $(dpkg --print-architecture) == amd64 ]] ||
    die 'Use a Debian 13 AMD64 guest.'
desktop=${XDG_CURRENT_DESKTOP:-}
[[ $EUID != 0 && ${desktop^^} == *XFCE* && -t 0 ]] ||
    die 'Run as the regular user in a local XFCE terminal.'
[[ -z ${SSH_CONNECTION:-} ]] || die 'Run from the UTM console.'

boot_id=$(cat /proc/sys/kernel/random/boot_id)
if [[ -f $repo/.kiwi-source-revision ]]; then
    read -r revision < "$repo/.kiwi-source-revision"
else
    revision=$(git -C "$repo" rev-parse HEAD)
fi
[[ $revision =~ ^[[:xdigit:]]{40}$ ]] || die 'A full source revision is required.'
read -r runner_digest _ < <(sha256sum < "${BASH_SOURCE[0]}")

results="$report/$phase.tsv"
changes="$report/changes.tsv"
failures=0

record() {
    local check=$1 status=$2 code=$3
    printf '%s\t%s\t%s\n' "$check" "$status" "$code" >> "$results"
    if [[ $status == fail ]]; then
        failures=$((failures + 1))
    fi
}

run_check() {
    local check=$1
    shift
    local -a codes=(0 0)
    local log="$report/logs/$check.log"
    printf '\n== %s ==\n' "$check"
    ANSIBLE_NOCOLOR=1 "$@" 2>&1 | tee "$log" || codes=("${PIPESTATUS[@]}")
    [[ ${codes[1]} == 0 ]] || die "Could not write $log"
    if [[ ${codes[0]} == 0 ]]; then
        record "$check" pass 0
    else
        record "$check" fail "${codes[0]}"
    fi
    awk -v check="$check" '
        /^TASK \[/ { task = $0; sub(/^TASK \[/, "", task); sub(/\].*$/, "", task) }
        /^changed: \[/ { print check "\t" task }
    ' "$log" | LC_ALL=C sort -u >> "$changes"
}

playbook() {
    (cd -- "$repo/ansible" && ansible-playbook "$@")
}

file_digest() {
    if [[ -f $1 ]]; then
        sha256sum < "$1"
    else
        printf 'absent\n'
    fi
}

ssh_metadata() {
    if [[ -d $HOME/.ssh ]]; then
        find "$HOME/.ssh" -printf '%P\t%y\t%m\t%s\t%T@\n' |
            LC_ALL=C sort | sha256sum
    else
        printf 'absent\n'
    fi
}

capture_configuration() {
    file_digest "$HOME/.gitconfig" > "$1/git-config"
    file_digest "${XDG_CONFIG_HOME:-$HOME/.config}/git/config" > "$1/git-xdg-config"
    ssh_metadata > "$1/ssh-metadata"
    file_digest "$HOME/.config/Code/User/settings.json" > "$1/vscode-settings"
    file_digest "$HOME/.config/xfce4/terminal/terminalrc" > "$1/xfce-terminal"
}

compare_configuration() {
    local name initial before after outcome
    printf 'configuration\tinitial\tfirst_run\trepeat_runs\n' > "$report/configuration.tsv"
    for name in git-config git-xdg-config ssh-metadata vscode-settings xfce-terminal; do
        initial=present
        if [[ $(< "$state/before/$name") == absent ]]; then
            initial=absent
        fi
        before=unchanged
        after=unchanged
        if ! cmp -s "$state/before/$name" "$state/after-start/$name"; then
            before=changed
            if [[ $initial == absent ]]; then
                before=created
            fi
        fi
        cmp -s "$state/after-start/$name" "$state/after-finish/$name" || after=changed
        outcome="$before/$after"
        case "$name:$outcome" in
            git-*:unchanged/unchanged|ssh-metadata:unchanged/unchanged|\
            vscode-settings:unchanged/unchanged|vscode-settings:created/unchanged|\
            xfce-terminal:*/unchanged)
                ;;
            *) record "preserve-$name" fail 1 ;;
        esac
        printf '%s\t%s\t%s\t%s\n' "$name" "$initial" "$before" "$after" >> "$report/configuration.tsv"
    done
}

check_firewall() {
    local status
    sudo -v || return
    status=$(sudo env LC_ALL=C ufw status verbose) || return
    printf '%s\n' "$status"
    [[ $status == *'Status: active'* && $status == *'Default: deny (incoming), allow (outgoing)'* ]]
}

check_ssh_server() {
    local unit details status=0
    for unit in ssh.service ssh.socket; do
        details=$(systemctl show "$unit" -p LoadState -p ActiveState -p UnitFileState) || return
        printf '%s\n%s\n' "$unit" "$details"
        [[ $details == *'LoadState=not-found'* ||
            ( $details == *'ActiveState=inactive'* &&
              ( $details == *'UnitFileState=disabled'* || $details == *'UnitFileState=masked'* ) ) ]] || status=1
    done
    return "$status"
}

check_periodic_updates() {
    local settings
    settings=$(apt-config dump) || return
    printf '%s\n' "$settings" | awk '/^APT::Periodic::/ { print }'
    [[ $settings == *'APT::Periodic::Update-Package-Lists "1";'* &&
        $settings == *'APT::Periodic::Unattended-Upgrade "1";'* ]]
}

check_uv() {
    local project="$state/uv"
    mkdir -- "$project" || return
    printf '[project]\nname = "kiwi-acceptance"\nversion = "0.1.0"\nrequires-python = ">=3.13"\n' > "$project/pyproject.toml" || return
    printf 'print("KIWI uv smoke test")\n' > "$project/main.py" || return
    (cd -- "$project" && "$HOME/.local/bin/uv" run --offline --no-config \
        --cache-dir "$state/uv-cache" --python /usr/bin/python3 main.py)
}

check_gitleaks() {
    local scan="$state/gitleaks" code=0
    mkdir -- "$scan" && git init -q "$scan" || return
    cat > "$state/gitleaks.toml" <<'CONFIG' || return
[[rules]]
id = "kiwi-acceptance-fixture"
description = "Synthetic acceptance test marker"
regex = '''kiwi-fixture-[0-9]{12}'''
CONFIG
    local -a scan_command=(gitleaks detect --no-git --source "$scan" --config "$state/gitleaks.toml" --redact --exit-code 23)
    "${scan_command[@]}" || return
    printf 'kiwi-fixture-%012d\n' 42 > "$scan/dummy.txt" || return
    "${scan_command[@]}" || code=$?
    [[ $code == 23 ]]
}

if [[ $phase == start ]]; then
    [[ -n $3 && -n $4 && $3 != *[$'\t\n\r']* && $4 != *[$'\t\n\r']* ]] ||
        die 'Provide a single-line UTM version and snapshot name.'
    [[ ! -e $report && ! -e $state ]] || die 'Choose a new report directory.'
    mkdir -- "$report" "$state"
    mkdir -- "$report/logs" "$state/before" "$state/after-start" "$state/after-finish"
    printf 'revision\t%s\nrunner_sha256\t%s\ndebian\t%s\narchitecture\tamd64\nutm_version\t%s\nsnapshot\t%s\n' \
        "$revision" "$runner_digest" "$(cat /etc/debian_version)" "$3" "$4" > "$report/environment.tsv"
    printf '%s\n%s\n%s\n' "$boot_id" "$revision" "$runner_digest" > "$state/start"
    printf 'phase\ttask\n' > "$changes"
    printf 'check\tstatus\tnotes\n' > "$report/desktop.tsv"
    for check in git-prompt xfce-session terminal-palette native-vscode spice-host-to-guest spice-guest-to-host clipboard-history automatic-login sudo-authentication screen-lock github-ssh; do
        printf '%s\tpending\t\n' "$check" >> "$report/desktop.tsv"
    done
    printf 'check\tstatus\texit_code\n' > "$results"
    capture_configuration "$state/before"
    run_check bootstrap-first bash "$repo/bootstrap.sh"
    run_check verify playbook verify.yml
    run_check explore playbook explore.yml
    capture_configuration "$state/after-start"
    touch "$state/start-complete"
    printf '\nReboot from the XFCE session, then run finish with the same report directory.\n'
else
    [[ -f $state/start-complete && -f $report/start.tsv ]] || die 'Complete start before running finish.'
    [[ ! -e $results ]] || die 'Finish already started. Keep the existing report.'
    mapfile -t start < "$state/start"
    [[ $boot_id != "${start[0]}" ]] || die 'Reboot the clone before running finish.'
    [[ $revision == "${start[1]}" ]] || die 'Use the same revision as start.'
    [[ $runner_digest == "${start[2]}" ]] || die 'Use the same acceptance script as start.'
    printf 'check\tstatus\texit_code\n' > "$results"
    run_check bash-aliases bash -ic 'alias ll la l gs gd gl fd bat && command -v starship'
    run_check firewall check_firewall
    run_check ssh-server check_ssh_server
    run_check periodic-updates check_periodic_updates
    run_check uv check_uv
    run_check gitleaks check_gitleaks
    run_check bootstrap-repeat bash "$repo/bootstrap.sh"
    run_check update playbook update.yml -K
    capture_configuration "$state/after-finish"
    compare_configuration
    if awk -F '\t' '$2 == "fail" { found=1 } END { exit !found }' "$report/start.tsv"; then
        failures=$((failures + 1))
    fi
    printf '\nTransfer the report directory after completing desktop.tsv. Keep %s on the clone.\n' "$state"
fi
printf 'Report directory: %s\n' "$report"
(( failures == 0 ))
