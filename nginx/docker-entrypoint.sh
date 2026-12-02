#!/bin/sh
set -e

mkdir -p /etc/nginx/certs

CERT=/etc/nginx/certs/localhost.crt
KEY=/etc/nginx/certs/localhost.key

if [ ! -f "$CERT" ] || [ ! -f "$KEY" ]; then
    echo "Generando certificado SSL autofirmado..."

    openssl req -x509 -nodes -days 365 \
        -newkey rsa:2048 \
        -keyout "$KEY" \
        -out "$CERT" \
        -subj "/CN=localhost" \
        -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"

    chmod 600 "$KEY"
else
    echo "El certificado SSL ya existe."
fi

echo "Iniciando Nginx..."
exec "$@"
