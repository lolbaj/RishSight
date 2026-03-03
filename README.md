# RishSight 👁️

**RishSight** brings professional system monitoring to Android. It provides a seamless way to run `btop` and `htop` via **Shizuku**, allowing you to see all system processes without needing full root access.

## Features
- **Full Process Visibility**: Unlike standard Termux, RishSight shows all system processes.
- **Optimized for Android**: Includes pre-configured settings to avoid common crashes and permission errors.
- **Terminal Fixing**: Automatically sets up `terminfo` to prevent "Error opening terminal" issues.
- **Safe Execution**: Uses Shizuku's `rish` to securely bridge into `/data/local/tmp`.

## Prerequisites
1.  **Shizuku**: Must be installed and active on your device.
    - [📺 Watch: How to setup Shizuku (Video Guide)](https://www.youtube.com/watch?v=R2_vD8Bf2Y8)
2.  **rish**: The Shizuku shell script must be installed in Termux.
    - **How to install rish:**
        1. Open the **Shizuku** app.
        2. Look for **"Use Shizuku in terminal apps"** and click **"View files"**.
        3. Click **"Export rish"** and save it to your downloads.
        4. In Termux, run: `cp /sdcard/Download/rish $PREFIX/bin/rish && chmod +x $PREFIX/bin/rish`
        5. *Alternatively*, many users find it easier to copy the **command** provided inside the Shizuku app under the terminal section and paste it into Termux.

## Quick Install

Run the following command in Termux:

```bash
git clone https://github.com/YOUR_USERNAME/RishSight.git
cd RishSight
chmod +x install.sh
./install.sh
```

### Add to Path
After installation, add the following line to your `~/.bashrc` or `~/.zshrc`:

```bash
export PATH="$PATH:$HOME/.local/bin"
```

## Usage
Simply type the name of the tool you want to use:

```bash
btop
```
or
```bash
htop
```

## Credits
- **btop**: [aristocratos/btop](https://github.com/aristocratos/btop)
- **htop**: [htop-dev/htop](https://github.com/htop-dev/htop)
- **Binaries**: [bekis/binaries-for-Android](https://github.com/bekis/binaries-for-Android)
- **Shizuku**: [RikkaApps/Shizuku](https://github.com/RikkaApps/Shizuku)
