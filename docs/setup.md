# Setup and maintenance

Use a local XFCE or WSL session with sudo privileges. See [WSL setup](wsl.md) for platform differences. Install from a snapshot. Do not run over SSH: firewall and SSH service changes may disconnect you. `update.yml` reapplies configuration and installs missing packages; it does not upgrade all software. Use `sudo apt update && sudo apt upgrade`, `pipx upgrade uv`, and VS Code extension updates separately. No automatic reboot is configured.

For Python: `uv python install 3.13`, `uv init`, `uv python pin 3.13`, `uv add requests`, `uv run main.py`. Commit `uv.lock` for applications.

GitHub: `ssh-keygen -t ed25519 -C "your-email"`, `ssh-add ~/.ssh/id_ed25519` (start an agent if needed), add the public key in GitHub settings, then `ssh -T git@github.com`. Verify the host fingerprint against GitHub documentation. See https://docs.github.com/en/authentication/connecting-to-github-with-ssh .

AI: evaluate [OpenAI Codex](https://developers.openai.com/codex/) and [Mistral Vibe](https://github.com/mistralai/mistral-vibe). Install manually from verified official instructions. No extension IDs or subscriptions assumed. Existing VS Code settings are preserved; merge the role's settings.json manually if necessary.

Desktop manual acceptance: disable automatic login, enable screen locking after 10 minutes via XFCE settings, confirm clipboard history is absent after logout/login, and test UTM copy/paste. Enable hidden files in Thunar if desired. These session-specific settings are deliberately not automated in this candidate.
