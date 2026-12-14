# Architecture

- Debian 13 only; AMD64 and ARM64 are intended targets, not yet validated.
- UTM is preferred but not required. The VM is disposable; commit work and back up necessary local data before deletion.
- Ansible manages local system packages and user configuration separately. APT is preferred; pipx isolates uv. VS Code uses its official signed APT repository.
- GitHub replaces Codeberg. Password management is outside scope. Ansible Vault is the standard for automation secrets; local ignored `.env` files are acceptable where appropriate.
- Bash, Starship and a muted dark palette provide a consistent workstation. AI is optional and manually authorized.
- Simplicity, clarity and reliability take precedence over perfection and complexity.
- The April 2026 repository informed the role/playbook structure only; no migration or legacy platform support.

References: [Ansible](https://docs.ansible.com/), [Debian](https://www.debian.org/), [VS Code Linux](https://code.visualstudio.com/docs/setup/linux), [uv](https://docs.astral.sh/uv/), [Starship](https://starship.rs/config/).

## WSL

The kernel fact selects WSL automatically. Shared packages and shell/Python roles are identical; native editor, XFCE and desktop hardening are excluded. Non-WSL targets retain the existing desktop behavior. This is not a generic server profile. Git identity, SSH files and Windows configuration are outside automation. See [WSL setup](wsl.md).
