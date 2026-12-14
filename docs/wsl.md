# Debian 13 on WSL 2

Use a regular Debian user with sudo access. Keep Git repositories in the Linux filesystem. Export the distribution from PowerShell before changing it (`wsl --export Debian <backup-path>`; adjust the distribution name).

Run `bash bootstrap.sh` from the repository. Then open a new Bash session. From `ansible/`, run `ansible-playbook explore.yml`, `ansible-playbook verify.yml`, and `ansible-playbook update.yml -K`.

The baseline detects WSL using the kernel fact. It installs common packages, Bash/Starship and uv (if enabled). Native VS Code, XFCE, SPICE, UFW and the hardening role are not installed or configured by the WSL path. Existing packages are not removed. Git identity and SSH files are not managed. The shell role manages its Bash block and backs up changed Starship configuration; review existing custom shell initialization before running.

For VS Code, optionally install it on Windows and use the official WSL extension. Editor configuration and extensions are not managed in WSL. Systemd, `/etc/wsl.conf`, Windows networking and Windows firewall remain outside scope. Apply Debian security updates manually as needed.

## Windows Terminal (optional)

Open Windows Terminal settings JSON and append the object from `config/windows-terminal/evi-it.json` to the existing `schemes` array (do not replace the settings file). Select `evi-it` as the Debian profile color scheme. Optionally install JetBrains Mono on Windows and select it for that profile. The 16 ANSI colors and foreground/background match the XFCE palette; cursor and selection colors are additional defaults. No Windows files are modified automatically.

References: [Microsoft WSL](https://learn.microsoft.com/windows/wsl/), [Windows Terminal color schemes](https://learn.microsoft.com/windows/terminal/customize-settings/color-schemes), [VS Code WSL](https://code.visualstudio.com/docs/remote/wsl).
