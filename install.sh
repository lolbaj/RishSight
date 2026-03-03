#!/data/data/com.termux/files/usr/bin/bash
set -e

# Project: RishSight
# Description: High-performance system monitoring (btop/htop) for Android via Shizuku.

# Configuration
BIN_REPO="https://github.com/bekis/binaries-for-Android.git"
INSTALL_DIR="$HOME/.rishsight"
# Fallback to existing directory if present
[ -d "$HOME/btop_binaries" ] && INSTALL_DIR="$HOME/btop_binaries"

CONF_DIR="$HOME/.config/rishsight"
LAUNCHER_DIR="$HOME/.local/bin"
TMP_BRIDGE="/sdcard/Download/rishsight_bridge"
ANDROID_TMP="/data/local/tmp"

echo "------------------------------------------------"
echo "        RishSight: Android System Monitoring    "
echo "------------------------------------------------"

# 1. Check Prerequisites
if ! command -v rish &> /dev/null; then
    echo "[!] Error: 'rish' (Shizuku shell) not found."
    echo "    Please install Shizuku and ensure 'rish' is in your PATH."
    exit 1
fi

# 2. Check/Install Dependencies
echo "[*] Checking dependencies..."
for pkg in git tar; do
    if ! command -v $pkg &> /dev/null; then
        echo "[*] Installing $pkg..."
        pkg install $pkg -y -q
    fi
done

# 3. Clone/Verify Binaries
if [ ! -d "$INSTALL_DIR" ]; then
    echo "[*] Cloning system binaries to $INSTALL_DIR..."
    git clone --depth 1 "$BIN_REPO" "$INSTALL_DIR"
else
    echo "[+] Found binaries at $INSTALL_DIR"
fi

# Verify the specific binaries exist
BTOP_SRC="$INSTALL_DIR/binaries/btop"
HTOP_SRC="$INSTALL_DIR/binaries/htop_static"

if [ ! -f "$BTOP_SRC" ] || [ ! -f "$HTOP_SRC" ]; then
    echo "[!] Error: Required binaries not found in $INSTALL_DIR/binaries/"
    echo "    Please check the directory or delete it and run this script again."
    exit 1
fi

# 4. Setup Terminal Database (terminfo)
echo "[*] Initializing terminal database via Shizuku..."
TERMINFO_TAR="$INSTALL_DIR/tar_files/terminfo.tar"
if [ -f "$TERMINFO_TAR" ]; then
    mkdir -p "$TMP_BRIDGE"
    cp "$TERMINFO_TAR" "$TMP_BRIDGE/"
    rish -c "tar -xf $TMP_BRIDGE/terminfo.tar -C $ANDROID_TMP/"
    rm -rf "$TMP_BRIDGE"
else
    echo "[!] Warning: terminfo.tar not found. UI might look glitchy."
fi

# 5. Create Optimized Config
mkdir -p "$CONF_DIR"
if [ ! -f "$CONF_DIR/btop.conf" ]; then
    echo "[*] Creating default Android-safe btop config..."
    cat <<EOC > "$CONF_DIR/btop.conf"
color_theme = "Default"
theme_background = True
truecolor = True
shown_boxes = "cpu mem proc"
update_ms = 500
proc_sorting = "cpu lazy"
net_iface = "wlan0"
EOC
fi

# 6. Generate Launchers
mkdir -p "$LAUNCHER_DIR"

echo "[*] Creating btop launcher..."
cat <<EOC > "$LAUNCHER_DIR/btop"
#!/data/data/com.termux/files/usr/bin/bash
BRIDGE="/sdcard/Download/btop_bridge"
mkdir -p "\$BRIDGE"
cp -L "$BTOP_SRC" "\$BRIDGE/btop"
cp -L "$CONF_DIR/btop.conf" "\$BRIDGE/btop.conf"
chmod -R 777 "\$BRIDGE"
rish -c "mkdir -p $ANDROID_TMP/.config/btop && cp \$BRIDGE/btop $ANDROID_TMP/btop && cp \$BRIDGE/btop.conf $ANDROID_TMP/.config/btop/btop.conf && chmod 755 $ANDROID_TMP/btop"
rm -rf "\$BRIDGE"
echo "[*] Launching btop via Shizuku..."
rish -c "HOME=$ANDROID_TMP XDG_CONFIG_HOME=$ANDROID_TMP/.config TERMINFO=$ANDROID_TMP/terminfo TERM=\$TERM $ANDROID_TMP/btop"
EOC

echo "[*] Creating htop launcher..."
cat <<EOC > "$LAUNCHER_DIR/htop"
#!/data/data/com.termux/files/usr/bin/bash
BRIDGE="/sdcard/Download/htop_bridge"
mkdir -p "\$BRIDGE"
cp -L "$HTOP_SRC" "\$BRIDGE/htop"
chmod -R 777 "\$BRIDGE"
rish -c "cp \$BRIDGE/htop $ANDROID_TMP/htop && chmod 755 $ANDROID_TMP/htop"
rm -rf "\$BRIDGE"
echo "[*] Launching htop via Shizuku..."
rish -c "HOME=$ANDROID_TMP TERMINFO=$ANDROID_TMP/terminfo TERM=\$TERM $ANDROID_TMP/htop"
EOC

chmod +x "$LAUNCHER_DIR/btop" "$LAUNCHER_DIR/htop"

# 7. Automate PATH and Aliases
echo "[*] Finalizing shell configuration..."
for shell_config in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.aliases"; do
    if [ -f "$shell_config" ]; then
        # Add PATH
        if ! grep -q ".local/bin" "$shell_config"; then
            echo 'export PATH="$PATH:$HOME/.local/bin"' >> "$shell_config"
        fi
        # Add Aliases
        if ! grep -q "rish-btop" "$shell_config"; then
            echo 'alias rish-btop="btop"' >> "$shell_config"
            echo 'alias rish-htop="htop"' >> "$shell_config"
        fi
    fi
done

echo "------------------------------------------------"
echo "[+] RishSight Installation Successful!"
echo "------------------------------------------------"
echo "Launch with: btop, htop, rish-btop, or rish-htop"
echo "------------------------------------------------"
