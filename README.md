# 🐧 Validation de Logiciel Embarqué en Environnement Virtuel (QEMU Raspberry Pi 3B)

[![QEMU](https://img.shields.io/badge/Emulator-QEMU_aarch64-FF6F00?style=for-the-badge&logo=qemu&logoColor=white)](https://www.qemu.org/)
[![Target](https://img.shields.io/badge/Hardware-Raspberry_Pi_3B-C51A4A?style=for-the-badge&logo=raspberrypi&logoColor=white)](https://www.raspberrypi.com/)
[![OS](https://img.shields.io/badge/OS-Raspberry_Pi_OS_(64--bit)-A22846?style=for-the-badge&logo=debian&logoColor=white)](https://www.raspberrypi.com/software/)
[![Linux](https://img.shields.io/badge/Platform-Embedded_Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)](https://kernel.org/)
[![Bash](https://img.shields.io/badge/Automation-Bash_Scripts-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![YOLOv8](https://img.shields.io/badge/Edge_AI-YOLOv8n-00FFFF?style=for-the-badge&logo=yolo&logoColor=black)](https://github.com/ultralytics/ultralytics)

Banc d'émulation et de validation logicielle sans cible matérielle physique (*Hardware-in-the-Loop simulation* alternative). Le projet configure et automatise l'émulation complète d'un **Raspberry Pi 3B (ARM Cortex-A53 / aarch64)** sous **QEMU**, permettant la compilation, l'exécution et la validation fonctionnelle d'applications sous **Linux embarqué** ainsi que le test de charges de travail **Edge AI (YOLOv8n)**.

---

## 📌 Architecture & Fonctionnement de l'Émulateur

L'environnement monte l'image système Raspberry Pi OS officielle, extrait les fichiers noyau (`kernel8.img`) et Device Tree (`bcm2710-rpi-3-b.dtb`), puis instancie la machine virtuelle avec redirection de port réseau :

```mermaid
flowchart TD
    subgraph Host ["💻 Système Hôte (Linux / Ubuntu)"]
        IMG["Image Disque<br/>(raspios-bullseye-arm64.img)"] --> KPARTX["Montage dynamique partitions<br/>(kpartx / loop0p1 & loop0p2)"]
        KPARTX --> BOOT["Extraction kernel8.img & DTB"]
        SSH_CLIENT["Client SSH / SCP<br/>(ssh -p 2222 pi@localhost)"]
    end

    subgraph QEMU ["⚙️ Émulateur QEMU (qemu-system-aarch64)"]
        BOOT --> VM["Machine Virtuelle : raspi3b (ARMv8 64-bit)"]
        VM --> KERNEL["Console série ttyAMA0 & Pilotes USB"]
        VM --> NET["Réseau Virtuel NAT + Port Forwarding :2222 -> :22"]
    end

    subgraph Guest ["🐧 Système Invité (Raspberry Pi OS)"]
        NET <--> SSH_CLIENT
        VM --> APP_TEST["Validation Applicative :<br/>• Binaires C / Linux Embarqué<br/>• Inférence Edge AI (YOLOv8n)"]
    end
```

---

## 🎯 Fonctionnalités Clés

- **Émulation Matérielle Complète (ARM64)** : Émulation du SoC Broadcom BCM2837 (`raspi3b`) avec prise en charge du Device Tree et du kernel 64-bit officiel.
- **Accès Réseau & Débogage Distant** : Redirection NAT du port SSH invité vers l'hôte (`hostfwd=tcp::2222-:22`), autorisant la connexion distante (`ssh -p 2222 pi@localhost`), le transfert de fichiers (`scp`) et le débogage.
- **Automatisation par Scripts Bash** : Scripts modulaires pour l'installation des dépendances (`install.sh`), la configuration de l'image disque (`setup.sh`) et le lancement/nettoyage du montage (`launch.sh`).
- **Validation Applicative Edge AI** : Déploiement et exécution validés du modèle de détection d'objets **YOLOv8n** dans l'environnement virtuel.

---

## 🔌 Paramètres de la Commande QEMU

Le script `scripts/launch.sh` exécute la commande suivante :

| Paramètre | Valeur | Rôle |
| :--- | :--- | :--- |
| `-M` | `raspi3b` | Modèle de carte émulé (Raspberry Pi 3 Model B, ARMv8). |
| `-kernel` | `/mnt/rpi_boot/kernel8.img` | Noyau Linux 64-bit extrait de la partition boot. |
| `-dtb` | `/mnt/rpi_boot/bcm2710-rpi-3-b.dtb` | Arbre des périphériques matériels (Device Tree Blob). |
| `-append` | `console=ttyAMA0 root=/dev/mmcblk0p2 rw rootwait` | Paramètres passés au noyau Linux au démarrage. |
| `-drive` | `file=...img,format=raw` | Image disque principale contenant le rootfs. |
| `-netdev` | `user,id=net0,hostfwd=tcp::2222-:22` | Réseau virtuel en mode utilisateur avec tunnel SSH vers le port 2222. |
| `-serial` | `stdio` | Redirection de la console série vers le terminal standard. |

---

## 📂 Structure du Répertoire

```text
qemuprojet/
├── docs/                     # Guides techniques et documentation d'émulation
├── resultats/                # Preuves de validation et captures d'écran
│   ├── captures/             # Captures d'écran du boot QEMU et inférence YOLO
│   └── RESULTATS.md          # Rapport détaillé des résultats obtenus
├── scripts/
│   ├── install.sh            # Installation de QEMU, kpartx et dépendances hôte
│   ├── setup.sh              # Téléchargement et préparation de l'image disque
│   └── launch.sh             # Montage des partitions, exécution QEMU et démontage
├── présentation qemu.pptx    # Support de présentation du banc de test
└── README.md                 # Documentation globale
```

---

## 🚀 Démarrage Rapide

### 1. Installation des Outils sur l'Hôte
```bash
sudo apt update
sudo apt install -y qemu-system-arm qemu-system-aarch64 kpartx
```

### 2. Lancement de la Machine Virtuelle
Exécutez le script qui monte automatiquement l'image disque et lance QEMU :
```bash
cd scripts
chmod +x *.sh
./launch.sh
```

### 3. Connexion à la Cible Émulée (Terminal Séparé)
Une fois le démarrage terminé, connectez-vous via SSH :
```bash
ssh -p 2222 pi@localhost
# Mot de passe par défaut : raspberry
```

---

## 📊 Résultats & Validation

Le banc virtuel a validé :
- L'initialisation complète de **Raspberry Pi OS 64-bit**.
- Le fonctionnement de la pile réseau et des échanges SSH/SCP sur le port `2222`.
- L'inférence et la détection d'objets en conditions réelles avec le modèle **YOLOv8n**.

Consultez le rapport complet : [resultats/RESULTATS.md](resultats/RESULTATS.md).

---

## 👨‍💻 Auteur

- **Ahmed KAMMOUN** — *Ingénieur en Systèmes Embarqués*
- [GitHub](https://github.com/AhmedKammoun10) • [LinkedIn](https://www.linkedin.com/in/ahmed-kammoun-b79196308) • [Portfolio](https://ahmedkammoun10.github.io/portfilio-Ahmed-KAMMOUN/)
