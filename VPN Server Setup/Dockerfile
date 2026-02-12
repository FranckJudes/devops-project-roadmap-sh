FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y \
        openvpn \
        easy-rsa \
        iptables \
        iproute2 \
        net-tools \
        kmod \
        curl \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /etc/openvpn/ccd /var/log/openvpn

COPY setup-server.sh /root/setup-server.sh
COPY create-client.sh /root/create-client.sh
COPY server.conf /etc/openvpn/server.conf

RUN chmod +x /root/setup-server.sh /root/create-client.sh

VOLUME ["/etc/openvpn", "/root/openvpn-ca"]

EXPOSE 1194/udp

VOLUME ["/shared"]

CMD ["/bin/bash", "-c", "/root/setup-server.sh && tail -f /dev/null"]
