Here's the flow, assuming the new drive is physically installed alongside (or instead of, in a bay) your current one, and you're booting from a NixOS installer USB — not touching your current OS drive at all.

**1. Boot the NixOS installer ISO**

Grab the latest minimal or graphical ISO, flash it to USB (`dd` or Etcher), boot from it. This runs entirely in RAM — nothing touches your existing drive unless you point tools at it.

**2. Identify the new drive carefully**

```
lsblk -o NAME,SIZE,MODEL,SERIAL
```

Double, triple check you've got the right device (e.g. `/dev/nvme1n1` vs `/dev/nvme0n1`). This is the single most important step — everything after this is destructive to whatever device you target.

**3. Partition the new drive**

Something like (GPT, EFI + LUKS):

```
parted /dev/nvmeXnY -- mklabel gpt
parted /dev/nvmeXnY -- mkpart ESP fat32 1MiB 513MiB
parted /dev/nvmeXnY -- set 1 esp on
parted /dev/nvmeXnY -- mkpart primary 513MiB 100%
```

Adjust sizes as you like; leave room if you want a separate swap partition, or skip that and use a swapfile instead (simpler, and your config currently expects a swap _device_ by label so decide which you actually want).

**4. LUKS2 + format, matching your config's labels exactly**

```
cryptsetup luksFormat --type luks2 --label sysfs /dev/nvmeXnY2
cryptsetup luksOpen /dev/nvmeXnY2 cryptroot

mkfs.btrfs /dev/mapper/cryptroot
mount /dev/mapper/cryptroot /mnt
btrfs subvolume create /mnt/@
btrfs subvolume create /mnt/@home
btrfs subvolume create /mnt/@nix
btrfs subvolume create /mnt/@snapshots
umount /mnt

mount -o subvol=@,compress=zstd,ssd,space_cache=v2,noatime /dev/mapper/cryptroot /mnt
mkdir -p /mnt/{home,nix,.snapshots,boot}
mount -o subvol=@home,compress=zstd,ssd,space_cache=v2,noatime /dev/mapper/cryptroot /mnt/home
mount -o subvol=@nix,compress=zstd,ssd,space_cache=v2,noatime /dev/mapper/cryptroot /mnt/nix
mount -o subvol=@snapshots,compress=zstd,ssd,space_cache=v2,noatime /dev/mapper/cryptroot /mnt/.snapshots

mkfs.fat -F32 -n efifs /dev/nvmeXnY1
mount /dev/nvmeXnY1 /mnt/boot
```

Then verify labels actually landed as expected before moving on:

```
blkid | grep -iE 'sysfs|efifs'
```

(If you're using a swap partition too, `mkswap -L swapfs /dev/nvmeXnYn` and `swapon` it — or add a swapfile instead and adjust your config's `swapDevices` accordingly.)

**5. Get your flake onto the installer environment**

The installer has network access, so pull it from wherever it lives:

```
nix-shell -p git
git clone <your-flake-repo-url> /tmp/nixos-config
```

Or if it's not pushed anywhere yet, `scp` it from your current machine, or just copy it off a USB stick.

**6. Drop your hardware-configuration.nix into the flake**

You already have the hand-written one from this conversation — put it in the flake directory as `hardware-configuration.nix` (or wherever your flake references it), overwriting/skipping the auto-generated one `nixos-generate-config --root /mnt` would otherwise produce. If you do run `nixos-generate-config --root /mnt` first (useful for cross-checking), just make sure your final file is the one you actually want, since the auto-generated one will use UUIDs instead of labels by default.

**7. Install**

```
nixos-install --flake /tmp/nixos-config#<your-hostname> --root /mnt
```

This builds and installs the full system per your flake's config, sets up the bootloader, and prompts you to set the root password (or skip if you manage that via your config/secrets).

**8. Reboot into the new drive**

Shut down, remove/deselect the old drive from boot order in firmware if needed, boot from the new one, confirm everything mounts and starts as expected.

Your current OS drive is never mounted, written to, or referenced anywhere in this process — the installer environment runs standalone in RAM, and every command above targets only the new device.
