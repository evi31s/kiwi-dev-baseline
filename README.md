# KIWI Development Baseline

Release 2026.12.2 — WSL support test candidate.

A disposable Debian 13 XFCE workstation (primarily UTM on macOS) or Debian 13 under WSL 2. GitHub is the intended Git host. No legacy migration is performed.

## Start

On Debian 13, log in as the intended regular user with sudo access. Take a VM snapshot or export the WSL distribution before installation. Extract this repository into your home directory (not a shared folder).

```sh
bash bootstrap.sh
```

Open a new shell after installation. On XFCE, review firewall and desktop settings before production access. On WSL, desktop and hardening roles are skipped; see [WSL setup](docs/wsl.md). Run:

```sh
cd ansible
ansible-playbook verify.yml
ansible-playbook explore.yml
ansible-playbook update.yml -K
```

Set Git identity manually (`git config --global user.name` and `user.email`). Generate a passphrase-protected SSH key and register its public key with GitHub. AI extensions are opt-in: install from the VS Code marketplace after checking publisher and permissions. See [setup](docs/setup.md).

Configuration: `ansible/vars.yml`. Existing VS Code settings are not overwritten; the role settings file can be merged manually. XFCE terminal settings are managed and backed up when changed. The baseline is intended for a dedicated development VM or WSL distribution, not an existing production server.

See [architecture](docs/architecture.md), [CLI reference](docs/cli-reference.md), [security](docs/security.md), and [acceptance tests](docs/acceptance.md).
