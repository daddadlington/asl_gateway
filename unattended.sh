#!/bin/sh
# 1. Install tools needed to download, decompress, and partition
apk update
apk add curl xz parted util-linux

# 2. Stream your GitHub Release image straight to the microSD card (/dev/mmcblk0)
curl -L "https://github.com/daddadlington/asl_gateway/releases/download/v1.0/2026-12-16-raspios-trixie-arm64-lite.img.xz" | xzcat | dd of=/dev/mmcblk0 bs=4M status=progress

# 3. Refresh partition table and mount the boot partition
sync
partprobe /dev/mmcblk0
sleep 2
mount /dev/mmcblk0p1 /mnt

# 4. Pull your declarative cloud-init configs from GitHub
curl -L "https://github.com/daddadlington/asl_gateway/blob/04236ddf7bbefd8e413ada5c201632bb539ba49b/user-data" -o /mnt/user-data
curl -L "https://github.com/daddadlington/asl_gateway/blob/47d540e7e5879a862bc39a31ad7bb129bcd21584/meta-data" -o /mnt/meta-data
curl -L "https://github.com/daddadlington/asl_gateway/blob/132cfdaefc5ec98a2ae5f08ee855d2418acc1926/network_config" -o /mnt/network-config

# 5. Clean up and shut down
umount /mnt
sync
poweroff
