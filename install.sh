#!/bin/bash
# Quick installer for PS4 ELF FTP Tool

echo "Installing PS4 ELF FTP Tool..."

apk add curl python3 py3-pip 2>/dev/null || true

mkdir -p ~/launcher
curl -fsSL https://raw.githubusercontent.com/karter-captain/ish-launcher/main/ps4-elf-ftp.sh -o ~/launcher/ps4-elf-ftp.sh
chmod +x ~/launcher/ps4-elf-ftp.sh

# Clean old aliases
sed -i '/alias launch=/d' ~/.profile 2>/dev/null
sed -i '/alias elfftp=/d' ~/.profile 2>/dev/null

echo 'alias elfftp="~/launcher/ps4-elf-ftp.sh"' >> ~/.profile
source ~/.profile 2>/dev/null || true

echo
echo "Done! Type 'elfftp' to open the tool."
echo
