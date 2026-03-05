#!/bin/bash

DOMAIN="semaphore.ktech.sn"
EMAIL="admin@ktech.sn"
SSL_DIR="/etc/nginx/ssl"

generate_self_signed() {
    echo "🔐 Génération certificat auto-signé..."
    openssl req -x509 -nodes -days 365 \
    -newkey rsa:2048 \
    -keyout $SSL_DIR/privkey.pem \
    -out $SSL_DIR/fullchain.pem \
    -subj "/CN=$DOMAIN"
}

check_cert_validity() {
    if [ -f "$SSL_DIR/fullchain.pem" ]; then
        echo "🔎 Vérification validité certificat..."
        openssl x509 -checkend 86400 -noout -in $SSL_DIR/fullchain.pem
        if [ $? -ne 0 ]; then
            echo "⚠ Certificat expiré ou proche expiration"
            return 1
        fi
        echo "✅ Certificat valide"
        return 0
    else
        return 1
    fi
}

request_letsencrypt() {
    echo "🌍 Tentative génération Let's Encrypt..."
    certbot certonly --webroot \
        --webroot-path=/var/www/certbot \
        --email $EMAIL \
        --agree-tos \
        --no-eff-email \
        -d $DOMAIN

    if [ -f "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" ]; then
        cp /etc/letsencrypt/live/$DOMAIN/fullchain.pem $SSL_DIR/
        cp /etc/letsencrypt/live/$DOMAIN/privkey.pem $SSL_DIR/
        echo "✅ Certificat Let's Encrypt installé"
    else
        echo "❌ Échec Let's Encrypt"
    fi
}

monitor_cert_changes() {
    echo "👀 Surveillance certificat..."
    inotifywait -m $SSL_DIR -e modify |
    while read path action file; do
        echo "🔄 Certificat modifié → Reload Nginx"
        nginx -s reload
    done
}

# --- LOGIQUE PRINCIPALE ---

if ! check_cert_validity; then
    request_letsencrypt
fi

if ! check_cert_validity; then
    generate_self_signed
fi

echo "🧪 Test configuration Nginx..."
nginx -t
if [ $? -ne 0 ]; then
    echo "❌ Configuration invalide"
    exit 1
fi

echo "🚀 Démarrage Nginx..."
nginx

monitor_cert_changes
