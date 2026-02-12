
set -e

SERVER_NAME="vpnserver"
KEY_NAME="serverVPN"
COUNTRY="FR"
PROVINCE="IDF"
CITY="Paris"
ORG="LabDocker"
EMAIL="admin@lab.local"
OU="IT"

echo "=========================================="
echo "Setup Serveur OpenVPN - Docker"
echo "=========================================="

echo "Configuration de l'autorité de certification..."
cd /root

if [ ! -f "/root/openvpn-ca/easyrsa" ]; then
    echo "Téléchargement de easy-rsa..."
    mkdir -p /root/openvpn-ca
    cd /root/openvpn-ca
    curl -L https://github.com/OpenVPN/easy-rsa/releases/download/v3.1.7/EasyRSA-3.1.7.tgz -o easyrsa.tgz
    tar xzf easyrsa.tgz --strip-components=1
    rm easyrsa.tgz
    chmod +x easyrsa
fi

cd /root/openvpn-ca

if [ ! -d "pki" ]; then
    echo "Initialisation de la PKI..."
    ./easyrsa init-pki
fi

if [ ! -f "pki/ca.crt" ]; then
    echo "Création de la CA..."
    EASYRSA_REQ_CN="cn_${SERVER_NAME}" ./easyrsa --batch build-ca nopass
fi

if [ ! -f "pki/crl.pem" ]; then
    echo "Création du certificat serveur..."
    ./easyrsa --batch build-server-full "server_${SERVER_NAME}" nopass
    EASYRSA_CRL_DAYS=3650 ./easyrsa gen-crl
fi

if [ ! -f "pki/ta.key" ]; then
    echo "Génération de la clé TLS-Auth..."
    openvpn --genkey --secret pki/ta.key
fi

echo "Copie des certificats..."
cp pki/ca.crt /etc/openvpn/
cp pki/private/ca.key /etc/openvpn/
cp pki/private/server_${SERVER_NAME}.key /etc/openvpn/
cp pki/issued/server_${SERVER_NAME}.crt /etc/openvpn/
cp pki/ta.key /etc/openvpn/
cp pki/crl.pem /etc/openvpn/

chmod 600 /etc/openvpn/*.key

if [ ! -f "/etc/openvpn/server.conf" ]; then
    echo "Erreur: server.conf manquant"
    exit 1
fi

echo "Activation du IP forwarding..."
echo 1 > /proc/sys/net/ipv4/ip_forward

echo "Serveur OpenVPN configuré !"
echo "Pour démarrer OpenVPN:"
echo "  openvpn --config /etc/openvpn/server.conf"
echo "=========================================="
