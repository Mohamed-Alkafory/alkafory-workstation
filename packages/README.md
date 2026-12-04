# Packages

`explicit.txt` is a **snapshot**, not an install manifest:

```bash
pacman -Qqe | sort > explicit.txt
```

It was captured on 2026-12-04 from a CachyOS install and contains 242 explicit
packages, including:

- kernels and hardware-specific NVIDIA/Intel drivers;
- CachyOS base packages, hooks, mirrorlists, and boot assets;
- firmware and filesystem tools;
- desktop packages from the official repos and the AUR.

Do **not** run `pacman -S - < explicit.txt`. It will try to install kernels and
drivers that may not match another machine.

`aur.txt` lists the AUR/foreign packages (`pacman -Qqm`) for reference.

## How to rebuild a similar machine

1. Install CachyOS (or Arch) normally, including a kernel and GPU driver.
2. Install the desktop stack:

   ```bash
   paru -S --needed hyprland caelestia-shell caelestia-cli \
     caelestia-sddm-locklike-git sddm kitty fish starship \
     btop cava fastfetch zed code brave-bin
   ```

3. Install the AUR helpers/theme packages you actually need from `aur.txt`.
4. Clone this repo and run `./install.sh`.
5. Apply the system integration:

   ```bash
   sudo ./scripts/setup-sddm.sh
   pkexec ./scripts/apply-caelestia-patches.sh
   ```

6. Reboot.

## Deliberate omissions

- No automated `pacman -Syu`. This workstation intentionally keeps a set of
  pending updates back; the repo records configuration, not update policy.
- No package cache, build directory, or AUR source is committed.
- Hardware-specific packages are documented, not enforced.
