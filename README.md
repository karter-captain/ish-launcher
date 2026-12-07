# PS4 ELF FTP Tool (iSH + HEN)

Simple FTP server that runs inside **iSH Shell** on your iPhone/iPad so you can easily transfer `.elf` files to your PS4 running **HEN**.

## Features

- One-click Start / Stop FTP server
- Serves a dedicated folder (`~/ps4-elfs`)
- Shows your device IP address
- Anonymous access (no username/password)
- Lightweight (uses Python pyftpdlib)

## Quick Install

Paste this into iSH:

```bash
apk add curl
mkdir -p ~/launcher
curl -fsSL https://raw.githubusercontent.com/karter-captain/ish-launcher/main/ps4-elf-ftp.sh -o ~/launcher/ps4-elf-ftp.sh
chmod +x ~/launcher/ps4-elf-ftp.sh
echo 'alias elfftp="~/launcher/ps4-elf-ftp.sh"' >> ~/.profile
source ~/.profile
```

Then run:

```bash
elfftp
```

## How to use

1. Open the tool with `elfftp`
2. Choose **1) Start FTP Server**
3. Note the IP address it shows (example: `192.168.1.42`)
4. On your PS4 (with HEN), open your FTP client and connect to:

   ```
   ftp://YOUR_IP:2121
   ```

5. Put your `.elf` files into the folder:

   ```
   /root/ps4-elfs
   ```

   (You can access this folder from the Files app or any iSH file browser)

## Manual Install (if curl fails)

```bash
mkdir -p ~/launcher
cd ~/launcher
cat > ps4-elf-ftp.sh
```

Paste the full script, then press `Ctrl+D`, then:

```bash
chmod +x ps4-elf-ftp.sh
echo 'alias elfftp="~/launcher/ps4-elf-ftp.sh"' >> ~/.profile
source ~/.profile
elfftp
```

## Notes

- Port used: **2121**
- Login: Anonymous (leave username & password empty)
- Make sure your iPhone/iPad and PS4 are on the **same Wi-Fi network**
