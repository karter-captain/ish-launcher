# iSH Advanced Launcher

A clean, menu-driven launcher for **iSH Shell** (Alpine Linux on iOS) with:

- Categories (Tools, Development, Games, System)
- Favorites
- Sideload apps/scripts from URL
- Add local scripts
- Run any command
- Auto-update from this repo

## Quick Install (recommended)

Paste this into iSH:

```bash
apk add curl
mkdir -p ~/launcher
curl -fsSL https://raw.githubusercontent.com/karter-captain/ish-launcher/main/launcher.sh -o ~/launcher/launcher.sh
chmod +x ~/launcher/launcher.sh
echo 'alias launch="~/launcher/launcher.sh"' >> ~/.profile
source ~/.profile
```

Then just type:

```bash
launch
```

## Manual Install

```bash
mkdir -p ~/launcher
cd ~/launcher
curl -O https://raw.githubusercontent.com/karter-captain/ish-launcher/main/launcher.sh
chmod +x launcher.sh
echo 'alias launch="~/launcher/launcher.sh"' >> ~/.profile
source ~/.profile
```

## Features

| Feature              | Description                                      |
|----------------------|--------------------------------------------------|
| Favorites            | Quick access to your most-used apps              |
| Categories           | Tools, Dev, Games, System                        |
| Sideload             | Download scripts/binaries from any URL           |
| Custom Apps          | Add local scripts or commands                    |
| Run any command      | Execute arbitrary shell commands                 |
| Auto-update          | One-click update from GitHub                     |

## Updating

Inside the launcher, choose option **10) Update Launcher**.

Or run manually:

```bash
curl -fsSL https://raw.githubusercontent.com/karter-captain/ish-launcher/main/launcher.sh -o ~/launcher/launcher.sh
chmod +x ~/launcher/launcher.sh
```

## License

MIT
