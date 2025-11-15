#!/bin/bash
echo "🚀 Lancement du Raspberry Pi virtuel..."
echo "========================================"

cd ~/projetqemu

# Monter l'image
echo "🗂️ Préparation de l'image..."
sudo kpartx -av 2023-05-03-raspios-bullseye-arm64.img
sudo mkdir -p /mnt/rpi_boot
sudo mount /dev/mapper/loop0p1 /mnt/rpi_boot

# Lancer QEMU
echo "🎯 Démarrage..."
echo "📢 Pour vous connecter : ssh -p 2222 pi@localhost"
echo "🔑 Mot de passe : raspberry"
echo "⏹️  Pour arrêter : Ctrl+A puis X"

qemu-system-aarch64 -M raspi3b \
  -kernel /mnt/rpi_boot/kernel8.img \
  -dtb /mnt/rpi_boot/bcm2710-rpi-3-b.dtb \
  -append "console=ttyAMA0 root=/dev/mmcblk0p2 rw rootwait" \
  -drive file=2023-05-03-raspios-bullseye-arm64.img,format=raw \
  -netdev user,id=net0,hostfwd=tcp::2222-:22 \
  -device usb-net,netdev=net0 \
  -usb \
  -device usb-tablet \
  -device usb-kbd \
  -serial stdio \
  -no-reboot

# Nettoyer
sudo umount /mnt/rpi_boot
sudo kpartx -d 2023-05-03-raspios-bullseye-arm64.img
