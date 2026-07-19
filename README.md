# apple-container-machine-archlinuxarm

A fully native, high-performance Arch Linux ARM (aarch64) microVM setup tailored for Apple Silicon Macs. This environment leverages macOS's native Virtualization.framework via the container machine engine to provide a full Linux kernel environment with a working systemd userland, integrated storage syncing, and persistent development layers.

## Features

- **Native Hypervisor Support**: Built directly on top of Apple's virtualization layer for near-zero performance overhead and maximum efficiency.
- **Full systemd Engine**: Runs as PID 1 with custom overrides specifically configured to bypass macOS sandbox security constraints.
- **Host Integration**: Automatically maps your macOS username, local file permissions, and your home directory (~) straight into the machine natively.

## Prerequisites

**Based on**: [Apple Container](https://github.com/apple/container) — available via Homebrew:

```bash
brew install container
```

For background service startup:
```bash
brew services start container
```

Or to start manually:
```bash
/opt/homebrew/opt/container/bin/container system start
```

⚠️ **Important**: When running `container machine run`, execute from your primary user home directory (`cd ~`), **not from protected system folders** like `~/Downloads`, `~/Desktop`, or `~/Documents`. Build and create commands work fine from anywhere, but the run command specifically requires unrestricted file access.

If you cloned this repo into a protected folder, simply `cd ~` before launching the microVM to avoid macOS security sandbox permission errors (Code=513).

## 🚀 Getting Started

### 1. Clone the Repository

Clone the project directly into your base user home directory to ensure you are outside of any macOS sandbox-restricted folders:

```bash
git clone git@github.com:waynelloyd/apple-container-machine-archlinuxarm.git ~/apple-container-machine-archlinuxarm
cd ~/apple-container-machine-archlinuxarm
```

### 2. Build the Machine Image

Compile the streamlined Arch Linux ARM image with core system development tools and Vim:

```bash
container build -t local/arch-machine:latest .
```

### 3. Provision the MicroVM Instance

Create the stateful virtual machine instance using Apple's specialized machine manager:

```bash
container machine create local/arch-machine:latest --name arch
```

### 4. Start & Enter the Machine

⚠️ **Important**: Switch out of any git repository in your home folder before running this command.

Launch the environment. This command boots the microVM, processes the systemd layer, maps your Mac user profile, and drops you into an interactive terminal session:

```bash
container machine run -n arch
```

### 5. Configure XRDP Password

The account created by Apple Container Machine is initially locked and cannot be used for XRDP authentication.

Before connecting with Microsoft Remote Desktop, set a password for your account:

```bash
container machine run -n arch --root
passwd <your-username>
```

After setting a password, connect to the machine using Microsoft Remote Desktop and the machine's current IP address.

## 🛠️ First-Time Setup: Install yay (AUR Helper)

Run these steps inside the Arch microVM as your normal (non-root) user. makepkg must not be run as root.

1) Update system and ensure build tools are present

```bash
sudo pacman -Syu --noconfirm
# base-devel and git are included in the provided image, but rerun to be sure
sudo pacman -S --needed --noconfirm base-devel git go
```

2) Clone and build yay (run as normal user):

```bash
git clone https://aur.archlinux.org/yay.git ~/yay
cd ~/yay && makepkg -si --noconfirm
```

3) Cleanup (optional):

```bash
cd ~ && rm -rf ~/yay
sudo pacman -Rns --noconfirm go   # optional: remove Go to save space
```

Quick one-line copy-paste (run inside the VM as your user):

```bash
sudo pacman -Syu --noconfirm && sudo pacman -S --needed --noconfirm base-devel git go && git clone https://aur.archlinux.org/yay.git ~/yay && cd ~/yay && makepkg -si --noconfirm && cd ~ && rm -rf ~/yay && sudo pacman -Rns --noconfirm go
```

Optional notes:
- If you encounter GPG key errors during makepkg, follow the makepkg output (usually `gpg --recv-keys <KEY>` or `pacman-key --recv-keys <KEY>`).
- Keep `go` installed if you plan to build Go-based AUR packages frequently.

Verify:

```bash
yay --version
```

## 🧼 Daily Management Commands

### Stop the Machine

To leave your active terminal session and cleanly power down the underlying hypervisor:

1. Type `exit` (or press Ctrl + D) inside the Arch terminal.
2. Stop the VM background daemon from your Mac terminal prompt:

```bash
container machine stop -n arch
```

### Set as Default Environment

If you don't want to type `-n arch` on every command, set it as your primary machine:

```bash
container machine set-default arch
```

Now you can boot and jump in from anywhere by simply running:

```bash
container machine run
```

## 🧹 Storage Housekeeping

### View Local Images & Core Components

To see what images are currently consuming space on your system:

```bash
container image list
```

**Note**: Do not delete `menci/archlinuxarm` or `ghcr.io/apple/containerization/vminit` as they are required system dependencies.

Credit: Built on top of the `menci/archlinuxarm` base image — thanks to the image maintainer (menci). Upstream image: https://hub.docker.com/r/menci/archlinuxarm

### Purge Build Cache & Reset Build Engine

To reclaim lost gigabytes of space hoarded by intermediate layers, completely tear down the background build compilation container (it will automatically recreate itself next time you run a build):

```bash
container builder delete --force
```

## 🛑 Troubleshooting: macOS Sandbox Permission Errors (Code=513)

### Error
```
Error Domain=NSCocoaErrorDomain Code=513 "You don't have permission."
NSUnderlyingError=Error Domain=NSPOSIXErrorDomain Code=1 "Operation not permitted"
```

### What is Happening?

This error is triggered by macOS's system-level privacy framework, not the container tool. Apple's native Virtualization.framework runs in a highly restricted security sandbox. When launching a microVM from protected directories (like `~/Downloads`, `~/Desktop`, or `~/Documents`), macOS blocks the hypervisor from allocating storage blocks or spawning core runtime binaries.

### Solution

Simply navigate to your home directory before running the machine:

```bash
cd ~
container machine run -n arch
```

## 📚 Useful Resources & Tips

### Migrating from GitHub Installation to Homebrew

If you previously installed `container` from GitHub, follow these steps to switch to the Homebrew-managed version:

1. Stop the running container system:
```bash
container system stop
```

2. Run the GitHub uninstaller:
```bash
/usr/local/bin/uninstall-container.sh -k
```
(You may be prompted for your administrator password)

3. Install via Homebrew:
```bash
brew install container
```

4. Start the service:
```bash
brew services start container
```

The Homebrew version will now manage automatic updates and startup behavior.
