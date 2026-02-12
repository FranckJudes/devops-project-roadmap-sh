#!/bin/bash
#
# Script de création de clients VPN OpenVPN
# Génère automatiquement le certificat et le fichier .ovpn complet
#
# Usage: ./create-client.sh <client_name> [server_ip]
#

set -e

# Couleurs pour l'affichage
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Vérification des arguments
if [ -z "$1" ]; then
    echo "=========================================="
    echo "Script de création de client VPN OpenVPN"
    echo "=========================================="
    echo -e "${RED}Erreur: Argument manquant${NC}"
    echo ""
    echo "Usage:"
    echo "  $0 <client_name> [server_ip]"
    echo ""
    echo "Arguments:"
    echo "  client_name  : Nom du client (ex: alice, bob, laptop)"
    echo "  server_ip    : IP ou domaine du serveur (optionnel)"
    echo ""
    echo "Exemples:"
    echo "  $0 alice"
    echo "  $0 alice 203.0.113.10"
    echo "  $0 bob vpn.monentreprise.com"
    echo ""
    exit 1
fi

# Variables
CLIENT_NAME="$1"
SERVER_IP="${2:-$(curl -s ifconfig.me)}"
CA_DIR="$HOME/openvpn-ca"
CLIENTS_DIR="$HOME/clients"
SERVER_NAME="server"

echo "=========================================="
echo "Création du client VPN: ${CLIENT_NAME}"
echo "=========================================="
echo "IP du serveur: ${SERVER_IP}"
echo ""

# Vérifier que Easy-RSA est installé
if [ ! -f "$CA_DIR/easyrsa" ]; then
    echo -e "${RED}Erreur: Easy-RSA n'est pas installé${NC}"
    echo "Installez-le d'abord avec: ./setup-easyrsa.sh"
    exit 1
fi

# Vérifier que la PKI est initialisée
if [ ! -d "$CA_DIR/pki" ]; then
    echo -e "${RED}Erreur: La PKI n'est pas initialisée${NC}"
    echo "Exécutez d'abord:"
    echo "  cd $CA_DIR"
    echo "  ./easyrsa init-pki"
    echo "  ./easyrsa build-ca nopass"
    echo "  ./easyrsa build-server-full server nopass"
    exit 1
fi

# Créer le dossier pour les clients
mkdir -p "$CLIENTS_DIR"

# Se déplacer dans le répertoire Easy-RSA
cd "$CA_DIR"

# Vérifier si le certificat existe déjà
if [ -f "pki/issued/${CLIENT_NAME}.crt" ]; then
    echo -e "${YELLOW}Attention: Le client ${CLIENT_NAME} existe déjà.${NC}"
    read -p "Voulez-vous le régénérer ? (o/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Oo]$ ]]; then
        echo "Opération annulée."
        exit 0
    fi
    # Révoquer l'ancien certificat
    echo "Révocation de l'ancien certificat..."
    ./easyrsa revoke "${CLIENT_NAME}" 2>/dev/null || true
    EASYRSA_CRL_DAYS=3650 ./easyrsa gen-crl
fi

# Générer le certificat client
echo "Génération du certificat client..."
./easyrsa build-client-full "${CLIENT_NAME}" nopass

echo "Création du fichier .ovpn..."

# Créer le fichier .ovpn avec tous les éléments intégrés
cat > "${CLIENTS_DIR}/${CLIENT_NAME}.ovpn" << EOF
# ============================================================================
# Fichier de configuration Client VPN OpenVPN
# Client: ${CLIENT_NAME}
# Serveur: ${SERVER_IP}
# Créé le: $(date)
# ============================================================================
# Ce fichier contient tous les certificats et clés nécessaires.
# Importez-le dans votre client OpenVPN.
# ============================================================================

client
dev tun
proto udp
remote ${SERVER_IP} 1194
resolv-retry infinite
nobind
user nobody
group nogroup
persist-key
persist-tun

# Chiffrement
cipher AES-128-GCM
auth SHA256
comp-lzo

# TLS
tls-client
tls-version-min 1.2
tls-cipher TLS-ECDHE-ECDSA-WITH-AES-128-GCM-SHA256
verify-x509-name ${SERVER_NAME}
key-direction 1

# Options DNS
ignore-unknown-option block-outside-dns
setenv opt block-outside-dns

# Authentification
dh none
verb 3

# ----------------------------------------------------------------------------
# Certificat de l'Autorité de Certification (CA)
# ----------------------------------------------------------------------------
<ca>
EOF

# Ajouter le certificat CA
cat pki/ca.crt >> "${CLIENTS_DIR}/${CLIENT_NAME}.ovpn"

cat >> "${CLIENTS_DIR}/${CLIENT_NAME}.ovpn" << EOF
</ca>

# ----------------------------------------------------------------------------
# Certificat du Client
# ----------------------------------------------------------------------------
<cert>
EOF

# Ajouter le certificat client
cat pki/issued/"${CLIENT_NAME}".crt >> "${CLIENTS_DIR}/${CLIENT_NAME}.ovpn"

cat >> "${CLIENTS_DIR}/${CLIENT_NAME}.ovpn" << EOF
</cert>

# ----------------------------------------------------------------------------
# Clé Privée du Client
# ----------------------------------------------------------------------------
<key>
EOF

# Ajouter la clé privée
cat pki/private/"${CLIENT_NAME}".key >> "${CLIENTS_DIR}/${CLIENT_NAME}.ovpn"

cat >> "${CLIENTS_DIR}/${CLIENT_NAME}.ovpn" << EOF
</key>

# ----------------------------------------------------------------------------
# Clé TLS-Auth
# ----------------------------------------------------------------------------
<tls-auth>
EOF

# Ajouter la clé TLS-Auth
cat pki/ta.key >> "${CLIENTS_DIR}/${CLIENT_NAME}.ovpn"

cat >> "${CLIENTS_DIR}/${CLIENT_NAME}.ovpn" << EOF
</tls-auth>

# ============================================================================
# FIN DE LA CONFIGURATION
# ============================================================================
EOF

# Définir les permissions sécurisées
chmod 600 "${CLIENTS_DIR}/${CLIENT_NAME}.ovpn"

echo ""
echo -e "${GREEN}=========================================="
echo "Client ${CLIENT_NAME} créé avec succès !"
echo "==========================================${NC}"
echo ""
echo "Fichier: ${CLIENTS_DIR}/${CLIENT_NAME}.ovpn"
echo ""

# Afficher les options de transfert
echo "Pour transférer ce fichier sur votre machine cliente:"
echo ""
echo "  # Via SCP:"
echo "  scp ${CLIENTS_DIR}/${CLIENT_NAME}.ovpn user@machine-cliente:~/"
echo ""
echo "  # Via rsync:"
echo "  rsync -avz ${CLIENTS_DIR}/${CLIENT_NAME}.ovpn user@machine-cliente:~/"
echo ""
echo "  # Afficher le contenu (pour copier/coller):"
echo "  cat ${CLIENTS_DIR}/${CLIENT_NAME}.ovpn"
echo ""

# Afficher les instructions d'importation
echo "Pour utiliser ce fichier:"
echo ""
echo "  # Linux:"
echo "  sudo openvpn --config ${CLIENT_NAME}.ovpn"
echo ""
echo "  # Windows:"
echo "  1. Téléchargez OpenVPN GUI: https://openvpn.net/community-downloads/"
echo "  2. Placez le fichier dans C:\\Program Files\\OpenVPN\\config\\"
echo "  3. Lancez OpenVPN GUI et connectez-vous"
echo ""
echo "  # macOS:"
echo "  brew install openvpn"
echo "  sudo openvpn --config ${CLIENT_NAME}.ovpn"
echo ""
echo "  # iOS/Android:"
echo "  1. Téléchargez OpenVPN Connect"
echo "  2. Transférez le fichier .ovpn"
echo "  3. Importez et connectez"
echo ""
echo "=========================================="
