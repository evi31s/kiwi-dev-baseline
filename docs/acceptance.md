# Acceptance checklist

For a clean-snapshot AMD64 UTM run, follow the [UTM acceptance test](../todo/verify-debian-utm-amd64.md) to collect and compare reports.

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

## WSL 2 acceptance (2026.12.2)

- [ ] Export the distribution before applying changes; record Git/SSH configuration locally.
- [ ] Run explore.yml and confirm WSL detection.
- [ ] Run bootstrap, verify, then update twice; inspect changes.
- [ ] Confirm desktop, editor and hardening tasks are skipped; no XFCE packages newly installed.
- [ ] Confirm existing Git identity, SSH files and WSL settings are unchanged.
- [ ] Open a new Bash session and verify aliases, prompt, uv and Git access.
- [ ] Optionally apply Windows Terminal palette and verify colors.
- [ ] Repeat desktop acceptance on Debian 13 XFCE before merging.
