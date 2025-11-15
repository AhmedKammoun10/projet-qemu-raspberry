#!/bin/bash
echo "📥 Téléchargement et configuration..."
echo "======================================"

# Créer le dossier du projet
mkdir -p ~/projetqemu
cd ~/projetqemu

# Télécharger l'image Raspberry Pi
echo "📥 Téléchargement en cours..."
wget https://downloads.raspberrypi.com/raspios_arm64/images/raspios_arm64-2023-05-03/2023-05-03-raspios-bullseye-arm64.img.xz

# Décompresser
echo "📦 Décompression..."
unxz 2023-05-03-raspios-bullseye-arm64.img.xz

# Redimensionner
echo "📏 Redimensionnement..."
qemu-img resize 2023-05-03-raspios-bullseye-arm64.img 16G

echo "✅ Configuration terminée !"
