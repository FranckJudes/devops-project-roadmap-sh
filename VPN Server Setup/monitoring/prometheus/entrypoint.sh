#!/bin/sh

CONFIG_FILE="/etc/prometheus/prometheus.yml"

if [ ! -f "$CONFIG_FILE" ]; then
  echo "Création automatique du fichier $CONFIG_FILE"
  mkdir -p /etc/prometheus
  cat <<'EOF' > "$CONFIG_FILE"
global:
  scrape_interval: 5s

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']
EOF
fi

echo " Lancement de Prometheus..."
exec /bin/prometheus --config.file="$CONFIG_FILE" --storage.tsdb.path=/prometheus
