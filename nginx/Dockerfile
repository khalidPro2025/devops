FROM nginx:stable-alpine

RUN apk add --no-cache openssl certbot bash inotify-tools
# Supprimer config par défaut
RUN rm /etc/nginx/conf.d/default.conf

# Copier configuration
COPY default.conf /etc/nginx/conf.d/default.conf

# Copier script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Créer dossier SSL
RUN mkdir -p /etc/nginx/ssl
RUN mkdir -p /var/www/certbot

ENTRYPOINT ["/entrypoint.sh"]
