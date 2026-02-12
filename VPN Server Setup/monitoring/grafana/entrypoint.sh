#!/bin/sh

DATASOURCE_FILE="/etc/grafana/provisioning/datasources/prometheus.yml"

mkdir -p /etc/grafana/provisioning/datasources

if [ ! -f "$DATASOURCE_FILE" ]; then
  echo "Création automatique de la datasource Grafana -> Prometheus"
  cat <<'EOF' > "$DATASOURCE_FILE"
apiVersion: 1

datasources:
  - name: Prometheus
    type: prometheus
    access: proxy
    url: http://prometheus:9090
    isDefault: true
EOF
fi

echo "Lancement de Grafana..."
exec /run.sh
