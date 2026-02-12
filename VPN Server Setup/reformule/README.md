# Guide de Déploiement VPN - Serveur OpenVPN 

Ce guide vous accompagne pas à pas dans l'installation et la configuration d'un **serveur OpenVPN** sur une machine Linux réelle (Ubuntu/Debian), ainsi que la création de clients VPN.




---

##  Étape 1 : Installation du Serveur OpenVPN

### 1.1 Mise à jour du système

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y openvpn easy-rsa ufw
```

### 1.2 Créer le répertoire de configuration

```bash
# Créer le répertoire Easy-RSA
make-cadir ~/openvpn-ca
cd ~/openvpn-ca
```

### 1.3 Configurer Easy-RSA

```bash
# Éditer les variables
nano vars
```

Ajoutez ou modifiez ces variables :
```bash
set_var EASYRSA_REQ_COUNTRY    "FR"
set_var EASYRSA_REQ_PROVINCE   "IDF"
set_var EASYRSA_REQ_CITY       "Paris"
set_var EASYRSA_REQ_ORG        "MonOrganisation"
set_var EASYRSA_REQ_EMAIL      "admin@monorganisation.com"
set_var EASYRSA_REQ_OU         "IT"
set_var EASYRSA_ALGO           "ec"
set_var EASYRSA_DIGEST         "sha256"
```

### 1.4 Initialiser la PKI (Public Key Infrastructure)

```bash
cd ~/openvpn-ca
./easyrsa init-pki
```

### 1.5 Créer l'Autorité de Certification (CA)

```bash
./easyrsa build-ca nopass
```
---

## 🔐 Étape 2 : Générer les Certificats du Serveur

### 2.1 Créer le certificat serveur

```bash
./easyrsa build-server-full server nopass
```

### 2.2 Générer la clé TLS-Auth

```bash
openvpn --genkey --secret pki/ta.key
```

### 2.3 Générer le CRL (Certificate Revocation List)

```bash
EASYRSA_CRL_DAYS=3650 ./easyrsa gen-crl
```

---

##  Étape 3 : Configuration du Serveur OpenVPN

### 3.1 Copier les certificats

```bash
sudo mkdir -p /etc/openvpn/server

sudo cp pki/ca.crt /etc/openvpn/server/
sudo cp pki/private/server.key /etc/openvpn/server/
sudo cp pki/issued/server.crt /etc/openvpn/server/
sudo cp pki/ta.key /etc/openvpn/server/
sudo cp pki/crl.pem /etc/openvpn/server/

sudo chmod 600 /etc/openvpn/server/*.key
```

### 3.2 Créer le fichier de configuration

```bash
sudo nano /etc/openvpn/server/server.conf
```

Copiez cette configuration :
```bash
port 1194
proto udp4
dev tun

ca ca.crt
cert server.crt
key server.key
dh none

# Réseau VPN
server 10.8.0.0 255.255.255.0
topology subnet

push "redirect-gateway def1 bypass-dhcp"
push "dhcp-option DNS 8.8.8.8"
push "dhcp-option DNS 8.8.4.4"

cipher AES-128-GCM
ncp-ciphers AES-128-GCM
auth SHA256
ecdh-curve prime256v1

tls-server
tls-version-min 1.2
tls-cipher TLS-ECDHE-ECDSA-WITH-AES-128-GCM-SHA256
tls-auth ta.key 0

compress lzo

# Révocation
crl-verify crl.pem

client-config-dir /etc/openvpn/server/ccd
keepalive 10 120

persist-key
persist-tun

# Logs
status /var/log/openvpn/status.log
log-append /var/log/openvpn.log
verb 6
mute 20

# Clients
max-clients 100
client-to-client

# Sécurité
user nobody
group nogroup
```

### 3.3 Créer le répertoire CCD

```bash
sudo mkdir -p /etc/openvpn/server/ccd
```

### 3.4 Activer le IP forwarding

```bash
echo 1 | sudo tee /proc/sys/net/ipv4/ip_forward

sudo nano /etc/sysctl.conf
```

Décommentez cette ligne :
```bash
net.ipv4.ip_forward=1
```

Appliquer :
```bash
sudo sysctl -p
```

### 3.5 Configurer les règles NAT (Network Address Translation)

```bash
ip route | grep default

sudo iptables -t nat -A POSTROUTING -s 10.8.0.0/24 -o eth0 -j MASQUERADE

sudo apt install -y iptables-persistent
sudo netfilter-persistent save
```

---

##  Étape 4 : Configuration du Pare-feu

### 4.1 Configurer UFW

```bash
sudo ufw allow OpenSSH

sudo ufw allow 1194/udp

sudo ufw enable

sudo ufw status
```

### 4.2 Autoriser le forwarding dans UFW

```bash
sudo nano /etc/default/ufw
```

Modifiez :
```bash
DEFAULT_FORWARD_POLICY="ACCEPT"
```

```bash
sudo nano /etc/ufw/before.rules
```

Ajoutez au début du fichier :
```bash
# START OPENVPN RULES
# NAT table rules
*nat
:POSTROUTING ACCEPT [0:0]
# Remplacez eth0 par votre interface principale
-A POSTROUTING -s 10.8.0.0/24 -o eth0 -j MASQUERADE
COMMIT
# END OPENVPN RULES
```

Redémarrer UFW :
```bash
sudo ufw reload
```

---

##  Étape 5 : Démarrer le Serveur

### 5.1 Créer le service systemd

```bash
sudo nano /etc/systemd/system/openvpn-server@.service
```

Contenu :
```ini
[Unit]
Description=OpenVPN service for %i
After=network.target

[Service]
Type=simple
ExecStart=/usr/sbin/openvpn --config /etc/openvpn/server/%i.conf
ExecRestart=/usr/sbin/openvpn --config /etc/openvpn/server/%i.conf
WorkingDirectory=/etc/openvpn/server
Restart=on-failure
RestartSec=5
User=root
Group=root

[Install]
WantedBy=multi-user.target
```

### 5.2 Activer et démarrer le service

```bash
# Recharger systemd
sudo systemctl daemon-reload

# Activer le service au démarrage
sudo systemctl enable openvpn-server@server

# Démarrer le service
sudo systemctl start openvpn-server@server

# Vérifier le statut
sudo systemctl status openvpn-server@server
```

### 5.3 Vérifier que le serveur écoute

```bash
# Vérifier le port
sudo ss -ulnp | grep 1194

# Vérifier les logs
sudo tail -f /var/log/openvpn.log
```

**Résultat attendu :**
```
udp   UNCONN   0    0    0.0.0.0:1194    0.0.0.0:*   users:(("openvpn",pid=1234,fd=3))
```

---

##  Étape 6 : Création de Clients VPN

### 6.1 Créer le script de création de clients

```bash
nano ~/create-client.sh
```

Copiez ce script :
```bash
#!/bin/bash
set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <client_name> [server_ip]"
    echo ""
    echo "Exemple:"
    echo "  $0 alice"
    echo "  $0 alice 203.0.113.10"
    echo "  $0 bob vpn.monentreprise.com"
    exit 1
fi

CLIENT_NAME="$1"
SERVER_IP="${2:-$(curl -s ifconfig.me)}"
CD_NAME="server"

echo "=========================================="
echo "Création du client: ${CLIENT_NAME}"
echo "IP du serveur: ${SERVER_IP}"
echo "=========================================="

cd ~/openvpn-ca

echo "Génération du certificat client..."
./easyrsa build-client-full ${CLIENT_NAME} nopass

echo "Création du fichier .ovpn..."

# Créer le dossier pour les clients
mkdir -p ~/clients

cat > ~/clients/${CLIENT_NAME}.ovpn << EOF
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
verify-x509-name server
key-direction 1
ignore-unknown-option block-outside-dns
setenv opt block-outside-dns
dh none
verb 3

<ca>
EOF
cat pki/ca.crt >> ~/clients/${CLIENT_NAME}.ovpn
cat >> ~/clients/${CLIENT_NAME}.ovpn << EOF
</ca>

<cert>
EOF
cat pki/issued/${CLIENT_NAME}.crt >> ~/clients/${CLIENT_NAME}.ovpn
cat >> ~/clients/${CLIENT_NAME}.ovpn << EOF
</cert>

<key>
EOF
cat pki/private/${CLIENT_NAME}.key >> ~/clients/${CLIENT_NAME}.ovpn
cat >> ~/clients/${CLIENT_NAME}.ovpn << EOF
</key>

<tls-auth>
EOF
cat pki/ta.key >> ~/clients/${CLIENT_NAME}.ovpn
cat >> ~/clients/${CLIENT_NAME}.ovpn << EOF
</tls-auth>
EOF

chmod 600 ~/clients/${CLIENT_NAME}.ovpn

echo "=========================================="
echo "Client ${CLIENT_NAME} créé !"
echo "=========================================="
echo "Fichier: ~/clients/${CLIENT_NAME}.ovpn"
echo ""
echo "Pour utiliser ce fichier :"
echo "1. Transférez-le sur votre machine cliente"
echo "2. Importez-le dans votre client OpenVPN"
echo "=========================================="
```

Rendre le script exécutable :
```bash
chmod +x ~/create-client.sh
```

### 6.2 Créer un client

```bash
~/create-client.sh alice
```

**Résultat :**
```
==========================================
Création du client: alice
IP du serveur: 203.0.113.10
==========================================
Génération du certificat client...
Création du fichier .ovpn...
==========================================
Client alice créé !
==========================================
Fichier: ~/clients/alice.ovpn

Pour utiliser ce fichier :
1. Transférez-le sur votre machine cliente
2. Importez-le dans votre client OpenVPN
==========================================
```

### 6.3 Transférer le fichier vers le client

```bash
# Via SCP
scp ~/clients/alice.ovpn user@machine-cliente:~/

# Via rsync
rsync -avz ~/clients/alice.ovpn user@machine-cliente:~/

# Afficher le contenu pour copier/coller
cat ~/clients/alice.ovpn
```

---

## 🧪 Étape 7 : Tester la Connexion

### 7.1 Depuis le serveur (diagnostic)

```bash
# Vérifier que le service tourne
sudo systemctl status openvpn-server@server

# Vérifier les connexions
sudo tail -f /var/log/openvpn.log

# Voir les interfaces réseau
ip addr show

# Vérifier l'interface tun0
ip addr show tun0
```

### 7.2 Depuis le client Linux

```bash
# Installer OpenVPN
sudo apt install -y openvpn

# Se connecter
sudo openvpn --config alice.ovpn

# Dans un autre terminal, vérifier
ip addr show tun0
ping 10.8.0.1
curl ifconfig.io  # Doit afficher l'IP du serveur
```

### 7.3 Depuis Windows

1. Télécharger **OpenVPN GUI** : https://openvpn.net/community-downloads/
2. Placer le fichier `.ovpn` dans `C:\Program Files\OpenVPN\config\`

### 7.4 Depuis macOS

```bash

# Se connecter
sudo openvpn --config alice.ovpn
```

Ou utiliser **OpenVPN Connect** depuis le Mac App Store.

### 7.5 Depuis iOS/Android

1. Télécharger **OpenVPN Connect**
2. Transférer le fichier `.ovpn` (via AirDrop, email, etc.)
3. Importer et connecter

---

## 🔧 Gestion des Certificats

### Lister les clients

```bash
cd ~/openvpn-ca
ls pki/issued/
```

