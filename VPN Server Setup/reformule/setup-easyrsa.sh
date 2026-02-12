#!/bin/bash
#
# Script d'installation automatisée d'Easy-RSA pour OpenVPN
# Compatible : Ubuntu 20.04+, Debian 11+
#

set -e

# Configuration
EASYRSA_VERSION="3.1.7"
EASYRSA_URL="https://github.com/OpenVPN/easy-rsa/releases/download/v${EASYRSA_VERSION}/EasyRSA-${EASYRSA_VERSION}.tgz"
INSTALL_DIR="$HOME/openvpn-ca"

# Couleurs pour l'affichage
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=========================================="
echo "Installation d'Easy-RSA pour OpenVPN"
echo "Version: ${EASYRSA_VERSION}"
echo "=========================================="

# Vérifier si le répertoire existe déjà
if [ -d "$INSTALL_DIR" ]; then
    echo -e "${YELLOW}Attention: Le répertoire ${INSTALL_DIR} existe déjà.${NC}"
    read -p "Voulez-vous continuer et écraser ? (o/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Oo]$ ]]; then
        echo "Installation annulée."
        exit 0
    fi
    echo -e "${YELLOW}Suppression de l'ancienne installation...${NC}"
    rm -rf "$INSTALL_DIR"
fi

# Créer le répertoire
echo "Création du répertoire ${INSTALL_DIR}..."
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR"

# Télécharger Easy-RSA
echo "Téléchargement d'Easy-RSA depuis GitHub..."
if command -v curl &> /dev/null; then
    curl -L "$EASYRSA_URL" -o easyrsa.tgz
elif command -v wget &> /dev/null; then
    wget "$EASYRSA_URL" -O easyrsa.tgz
else
    echo -e "${RED}Erreur: Ni curl ni wget n'est installé.${NC}"
    echo "Installez l'un d'eux: sudo apt install -y curl"
    exit 1
fi

# Extraire l'archive
echo "Extraction de l'archive..."
tar xzf easyrsa.tgz --strip-components=1
rm easyrsa.tgz

# Rendre le script exécutable
chmod +x easyrsa

echo -e "${GREEN}Easy-RSA installé avec succès !${NC}"
echo "=========================================="
echo "Répertoire: ${INSTALL_DIR}"
echo ""
echo "Prochaines étapes :"
echo "1. Configurer les variables:"
echo "   cd ${INSTALL_DIR}"
echo "   nano vars"
echo ""
echo "2. Initialiser la PKI:"
echo "   ./easyrsa init-pki"
echo ""
echo "3. Créer l'Autorité de Certification:"
echo "   ./easyrsa build-ca nopass"
echo ""
echo "4. Générer le certificat serveur:"
echo "   ./easyrsa build-server-full server nopass"
echo "=========================================="
