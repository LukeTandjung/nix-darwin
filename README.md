This is my dotfile. There are many like it, but this one is mine.
<img width="1920" height="1080" alt="mac_rice" src="https://github.com/user-attachments/assets/c43ca385-b24b-4a18-8350-43531d7c1efd" />

Most people would rice a minimal Linux distro like Arch or NixOS (NixOS is better if you really want to know).

Not only did I choose to rice my NixOS setup, I also decided to undo the billions of dollars of investment and countless designer manhours Apple has invested into their design system, and riced my Mac. Liquid Glass is overrated anyway.

- **Theme**: Base16 Kanagawa by rebelot.
- **Status Bar**: DankMaterialShell for NixOS, Bartender for Darwin
- **Window Tiling Manager**: Hyprland for NixOS and AeroSpace for Darwin
- **Terminal Emulator**: Tern
- **zsh Styling**: oh-my-posh

To install, you need Nix and nix-darwin. Clone the repo and symlink appropriately.
For example, if you clone to `~/nix-darwin`, create the symlink `/etc/nix-darwin -> ~/nix-darwin`.

### Manual Steps (Fresh NixOS Install)

Assumes `flake.nix` and `modules/hosts/Lukes-Um790.nix` are already configured in the repo.

1. **Get networking up**

   On ethernet, it should just work. Test with:
   ```bash
   ping google.com
   ```
   If you need Wi-Fi:
   ```bash
   sudo systemctl start wpa_supplicant
   wpa_cli
   > add_network 0
   > set_network 0 ssid "YOUR_WIFI_NAME"
   > set_network 0 psk "YOUR_WIFI_PASSWORD"
   > enable_network 0
   > quit
   ```

2. **Find your disk**
   ```bash
   lsblk
   ```
   You'll see your NVMe drive, probably `nvme0n1`.

3. **Partition, format, and install with disko**
   ```bash
   sudo nix --experimental-features "nix-command flakes" run \
     github:nix-community/disko/latest#disko-install -- \
     --write-efi-boot-entries \
     --flake github:LukeTandjung/nix-darwin#Lukes-Um790 \
     --disk main /dev/nvme0n1
   ```
   This creates the GPT layout from
   `modules/hosts/machines/Lukes-Um790/disko.nix`, formats and mounts it, and
   installs NixOS. Replace `/dev/nvme0n1` with your disk from `lsblk`.

4. **Reboot**
   ```bash
   sudo reboot
   ```

5. **Clone the repo after boot**
   ```bash
   git clone https://github.com/LukeTandjung/nix-darwin.git ~/nix-darwin
   ```

   For a new machine, add a host module and disko layout, then generate only
   the non-filesystem hardware config with `nixos-generate-config
   --no-filesystems` (or omit the filesystem section); disko owns the disk
   layout and `fileSystems`.

---

### Manual Steps (Fresh Mac)

These cannot be automated through nix-darwin and must be done once per fresh macOS install.

1. **Install Xcode Command Line Tools**
   ```bash
   xcode-select --install
   ```

2. **Grant Accessibility Permissions**
   - Go to **System Settings > Privacy & Security > Accessibility**
   - Add AeroSpace

3. **Create Desktop Workspaces**
   - Open Mission Control (swipe up with three/four fingers or Ctrl+Up)
   - Click the **+** button in the top Spaces bar to add workspaces
   - Optionally enable native space switching in **System Settings > Keyboard > Keyboard Shortcuts > Mission Control > Switch to Desktop 1/2/3/etc.**
