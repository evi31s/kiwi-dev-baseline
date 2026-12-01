# KIWI Development Baseline

Release 2026.12.1 — initial test candidate.

A disposable Debian 13 XFCE workstation, primarily hosted in UTM on macOS. GitHub is the intended Git host. No legacy migration is performed.

## Start

On a fresh Debian 13 XFCE installation, log in as the intended desktop user with sudo access. Take a VM snapshot. Extract this repository into your home directory (not a shared folder).

```sh
bash bootstrap.sh
```

Log out and back in after installation. Review the firewall and desktop settings before using the VM for production access. Run:

```sh
cd ansible
ansible-playbook verify.yml
ansible-playbook explore.yml
ansible-playbook update.yml -K
```

Set Git identity manually (`git config --global user.name` and `user.email`). Generate a passphrase-protected SSH key and register its public key with GitHub. AI extensions are opt-in: install from the VS Code marketplace after checking publisher and permissions. See [setup](docs/setup.md).

Configuration: `ansible/vars.yml`. Existing VS Code settings are not overwritten; the role settings file can be merged manually. XFCE terminal settings are managed and backed up when changed. The baseline is intended for a dedicated VM, not an existing production server.

See [architecture](docs/architecture.md), [CLI reference](docs/cli-reference.md), [security](docs/security.md), and [acceptance tests](docs/acceptance.md).
