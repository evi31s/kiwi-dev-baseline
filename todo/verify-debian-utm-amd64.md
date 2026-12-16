---
title: "Verify Debian 13 on UTM (AMD64)"
issue: "https://github.com/evi31s/kiwi-dev-baseline/issues/2"
depends_on: []
---

# Verify Debian 13 on UTM (AMD64)

Use a disposable clone to verify that the baseline rebuilds from a clean Debian 13 XFCE snapshot, survives a reboot, and can be reapplied without unexpected changes. This run covers the AMD64 guest. [ARM64 verification](https://github.com/evi31s/kiwi-dev-baseline/issues/4) has its own issue.

## Prepare the clone

1. Keep the development guest running. Clone the UTM instance and restore the **clone** to the snapshot taken before the first baseline installation. Record the snapshot name and the UTM app version. If the clone has no copy of that snapshot, use a fresh Debian 13 AMD64 XFCE guest and take a snapshot before applying the baseline.
2. Boot the clone and log in to XFCE as the regular desktop user with sudo access. Make the same host shared folder available to both guests. The clone needs write access to export its report. Check the mount options with `findmnt --mountpoint /path/to/mounted/shared/folder`. If the development guest has a read-only mount, place the source archive in the shared folder from the host. Use the UTM console for the test.
3. Use the source archive in the shared folder if one has already been prepared for this run. To build one from the development checkout, set the shared folder path and run the following. The archive uses the committed baseline at `HEAD` and includes the current test script so you can also run it during review.

   ```bash
   shared='/path/to/mounted/shared/folder'
   bundle=$(mktemp -d)
   git archive HEAD | tar -xf - -C "$bundle"
   install -Dm644 tests/utm-acceptance.sh "$bundle/tests/utm-acceptance.sh"
   install -Dm644 todo/verify-debian-utm-amd64.md "$bundle/todo/verify-debian-utm-amd64.md"
   git rev-parse HEAD > "$bundle/.kiwi-source-revision"
   tar -czf "$shared/kiwi-utm-source.tar.gz" -C "$bundle" .
   ```

4. In the clone, extract the archive to a new directory in your home folder. Keep the checkout and report on the clone's local disk while testing. Choose a new report path for each run.

   ```bash
   shared='/path/to/mounted/shared/folder'
   mkdir "$HOME/kiwi-utm-test"
   tar -xzf "$shared/kiwi-utm-source.tar.gz" -C "$HOME/kiwi-utm-test"
   cd "$HOME/kiwi-utm-test"
   report="$HOME/kiwi-utm-amd64-run1"
   bash tests/utm-acceptance.sh start "$report" '<UTM version>' '<snapshot name>'
   ```

The first phase runs the normal bootstrap, verify, and explore commands and records their output and exit codes. A failed check is recorded in the report. Review the initial results and keep the report if the install fails.

## Reboot and finish

Reboot the clone and log back into XFCE. Do the desktop checks before reapplying the baseline. In the report's `desktop.tsv`, set each status to `pass`, `fail`, or `pending` and add a short note where useful. Keep Git, SSH, VS Code, and terminal settings as they are until the automated comparisons finish.

| Check | What to verify |
| --- | --- |
| `git-prompt` | Open an interactive Bash terminal in a disposable Git repository. The prompt shows the branch. |
| `xfce-session`, `terminal-palette`, `native-vscode` | XFCE starts after reboot. Open XFCE Terminal and inspect the palette. Open native VS Code and a local file. |
| `spice-host-to-guest`, `spice-guest-to-host` | Copy harmless text between the macOS host and the clone in each direction. |
| `clipboard-history` | Log out and back in. Check that the XFCE clipboard history panel item or applet is absent. |
| `automatic-login` | The reboot showed a login prompt before the desktop session began. |
| `sudo-authentication` | Run `sudo -k` then `sudo -v` and confirm sudo prompts for authentication. |
| `screen-lock` | Leave the clone idle for 10 minutes and confirm returning to the desktop requires unlocking. Record any manual setting you applied. |
| `github-ssh` | After `finish`, use a test key and run `ssh -T git@github.com`. Record whether GitHub reports successful SSH authentication. |

From the clone's XFCE terminal, run:

```bash
cd "$HOME/kiwi-utm-test"
report="$HOME/kiwi-utm-amd64-run1"
bash tests/utm-acceptance.sh finish "$report"
```

The second phase checks Bash aliases, UFW, the SSH service and socket, unattended-upgrades configuration, uv, and Gitleaks with a synthetic marker. It repeats bootstrap and runs update. The script verifies that the clone rebooted and that the source revision and runner match the first phase.

Run optional AI checks separately. If the snapshot has existing XFCE terminal settings that are replaced, check for the original backup beside `terminalrc` and record the result. The configuration report compares Git configuration and VS Code settings by content and SSH files by metadata. The latter covers file presence, size, mode, and modification time.

## Transfer and compare results

From the clone, copy the report directory through the shared folder. Set `shared` to its actual mount path. The sibling `.state` directory holds local comparison data and smoke-test files and stays on the clone.

```bash
shared='/path/to/mounted/shared/folder'
cp -r "$HOME/kiwi-utm-amd64-run1" "$shared/"
```

| Report file | Contents |
| --- | --- |
| `environment.tsv` | Baseline revision, runner checksum, Debian version, architecture, UTM version, and snapshot. |
| `start.tsv`, `finish.tsv` | Check statuses and command exit codes. |
| `changes.tsv` | Changed Ansible tasks by run. |
| `configuration.tsv` | Configuration changes after the first run and across the repeat runs. |
| `desktop.tsv` | Manual results. |
| `logs/` | Per-command output, including Ansible play recaps. |

Use `diff -u` on corresponding TSV files from separate runs. For repeat bootstrap and update, review the changed task names alongside the logs. Package index refreshes are expected, especially in the editor install task. Inspect changes outside those cache refreshes and record any unexplained differences on the issue. Review logs before sharing excerpts on GitHub.

## Acceptance and evidence

- [ ] Record the tested environment and clean snapshot.
- [ ] Capture the first bootstrap, verify and explore runs and the post-reboot desktop and hardening checks.
- [ ] Review the repeat-run changes and configuration preservation.
- [ ] Record results and remaining checks on the issue or in a linked report.

A tester previously reported that the README rebuilt the workstation from a clean snapshot. This report predates the runner and does not include comparable logs. [Reported rebuild](https://github.com/evi31s/kiwi-dev-baseline/issues/2#issuecomment-7751835790)

The runner passed Bash syntax and ShellCheck. A Debian 13 AMD64 container dry run used stubbed bootstrap, Ansible, and system services to verify report generation, pre-reboot rejection, changed-task collection, and continued evidence collection after a failed command. The uv and Gitleaks smoke tests ran with the installed tools. The full runner and desktop checks are pending on the UTM clone.
