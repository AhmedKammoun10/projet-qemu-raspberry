#!/bin/bash
echo "🔧 Installation des outils..."
echo "=============================="

# Mettre à jour le système
sudo apt update
sudo apt upgrade -y

# Installer les outils
sudo apt install -y qemu-system-arm qemu-utils kpartx wget unxz ssh

echo "✅ Installation terminée !"
echo "📢 Outils installés : QEMU, kpartx, wget, unxz, ssh"
