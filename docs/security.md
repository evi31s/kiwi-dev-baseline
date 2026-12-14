# Security

Use Ansible Vault (`ansible-vault create vault.yml`, `ansible-vault edit vault.yml`, `ansible-playbook site.yml --ask-vault-pass`). Use distinct passwords for distinct trust domains. Vault protects data at rest only; use `no_log: true` for secret-bearing tasks. Never commit plaintext secrets. Local `.env` files should have mode 0600 and be ignored in each project; `.env.example` contains placeholders only. Do not paste secrets into shell commands or AI prompts. Clipboard history removal does not erase the current clipboard or other applications' history.

Use passphrase-protected SSH keys. Keep production credentials outside AI-accessible workspaces. Review agent permissions and diffs. Host disk encryption and backups are outside guest automation. Check sudo policy and automatic login manually. UFW initialization does not overwrite existing active firewall rules. Review IPv6 and SSH socket state manually.

Gitleaks and pre-commit are installed, not automatically enabled for every repository. Run `gitleaks --help` to determine the installed version's scan syntax (typically `gitleaks git` or older `gitleaks detect`). Configure project-specific hooks and test them with dummy secrets. Hooks are not a security boundary.

References: https://docs.ansible.com/ansible/latest/vault_guide/index.html ; https://github.com/gitleaks/gitleaks ; https://pre-commit.com/ ; https://wiki.debian.org/UnattendedUpgrades .

Under WSL the entire hardening role is skipped. Maintain Windows firewall, host security, WSL package updates and any exposed Linux services separately. No SSH service or WSL network configuration is changed.
