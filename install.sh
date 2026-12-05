#!/bin/bash
# One-liner installer for iSH Advanced Launcher

echo "Installing iSH Advanced Launcher..."

apk add curl 2>/dev/null || true

mkdir -p ~/launcher
curl -fsSL https://raw.githubusercontent.com/karter-captain/ish-launcher/main/launcher.sh -o ~/launcher/launcher.sh
chmod +x ~/launcher/launcher.sh

# Add alias if it doesn't already exist
if ! grep -q 'alias launch=' ~/.profile 2>/dev/null; then
    echo 'alias launch="~/launcher/launcher.sh"' >> ~/.profile
fi

source ~/.profile 2>/dev/null || true

echo
echo "Done! Type 'launch' to open the launcher."
echo
