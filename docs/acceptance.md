# Acceptance checklist

- [ ] Fresh Debian 13 XFCE VM snapshot; run bootstrap as desktop user.
- [ ] Run verify.yml and explore.yml; review all output.
- [ ] Run bootstrap again; inspect unexpected changes.
- [ ] Reboot; verify Bash aliases, Git prompt, terminal palette and VS Code.
- [ ] Verify `sudo ufw status verbose`, `systemctl status ssh ssh.socket`, and unattended-upgrades configuration.
- [ ] Verify no automatic login, sudo requires authentication, lock after 10 minutes, clipboard history absent and UTM clipboard works.
- [ ] Create disposable Git repository; test uv, GitHub SSH, and Gitleaks with a dummy secret.
- [ ] Test AI separately without real credentials in the workspace.
- [ ] Repeat on ARM64 before declaring support validated.

No live Debian VM tests were performed during generation. Package availability, marketplace access, and desktop behavior remain to be verified.
