#!/bin/bash
set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <client_name> [server_ip]"
    echo ""
    echo "Exemple:"
    echo "  $0 alice"
    echo "  $0 alice 192.168.1.100"
    exit 1
fi

CLIENT_NAME="$1"
SERVER_NAME="vpnserver"
SERVER_IP="${2:-$(hostname -I | awk '{print $1}')}"

echo "=========================================="
echo "Création du client: ${CLIENT_NAME}"
echo "IP du serveur: ${SERVER_IP}"
echo "=========================================="

if ! docker ps | grep -q openvpn-server; then
    echo "Erreur: Le conteneur openvpn-server n'est pas démarré"
    echo "Lancez d'abord: docker-compose up -d"
    exit 1
fi

echo "Génération du certificat..."
docker exec openvpn-server bash -c "
    cd /root/openvpn-ca
    ./easyrsa --batch build-client-full ${CLIENT_NAME} nopass
"

echo "Génération du fichier .ovpn localement..."

docker exec openvpn-server cat /root/openvpn-ca/pki/ca.crt > /tmp/ca.crt
docker exec openvpn-server cat /root/openvpn-ca/pki/issued/${CLIENT_NAME}.crt > /tmp/${CLIENT_NAME}.crt
docker exec openvpn-server cat /root/openvpn-ca/pki/private/${CLIENT_NAME}.key > /tmp/${CLIENT_NAME}.key
docker exec openvpn-server cat /root/openvpn-ca/pki/ta.key > /tmp/ta.key

cat > shared/${CLIENT_NAME}.ovpn << EOF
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
cipher AES-128-GCM
auth SHA256
comp-lzo
tls-client
tls-version-min 1.2
tls-cipher TLS-ECDHE-ECDSA-WITH-AES-128-GCM-SHA256
verify-x509-name server_${SERVER_NAME} name
ignore-unknown-option block-outside-dns
setenv opt block-outside-dns
dh none
verb 3

<ca>
EOF
cat /tmp/ca.crt >> shared/${CLIENT_NAME}.ovpn
cat >> shared/${CLIENT_NAME}.ovpn << EOF
</ca>

<cert>
EOF
cat /tmp/${CLIENT_NAME}.crt >> shared/${CLIENT_NAME}.ovpn
cat >> shared/${CLIENT_NAME}.ovpn << EOF
</cert>

<key>
EOF
cat /tmp/${CLIENT_NAME}.key >> shared/${CLIENT_NAME}.ovpn
cat >> shared/${CLIENT_NAME}.ovpn << EOF
</key>

<tls-auth>
EOF
cat /tmp/ta.key >> shared/${CLIENT_NAME}.ovpn
cat >> shared/${CLIENT_NAME}.ovpn << EOF
</tls-auth>
key-direction 1
EOF

rm -f /tmp/ca.crt /tmp/${CLIENT_NAME}.crt /tmp/${CLIENT_NAME}.key /tmp/ta.key

echo "=========================================="
echo "Client ${CLIENT_NAME} créé !"
echo "=========================================="
echo "Fichier: shared/${CLIENT_NAME}.ovpn"
echo ""
echo "Pour tester la connexion depuis le client Docker:"
echo "  docker exec openvpn-client openvpn --config /shared/${CLIENT_NAME}.ovpn &"
echo ""
echo "Pour tester depuis votre machine:"
echo "  Importez shared/${CLIENT_NAME}.ovpn dans votre client OpenVPN"
echo "=========================================="
