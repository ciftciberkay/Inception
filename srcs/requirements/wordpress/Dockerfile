FROM debian:12

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
       ca-certificates curl tar util-linux php8.2-fpm php8.2-cli php8.2-mysql \
       php8.2-curl php8.2-gd php8.2-mbstring php8.2-xml php8.2-zip \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /run/php /usr/src/wordpress /var/www/html \
    && sed -i 's|^listen = .*|listen = 0.0.0.0:9000|' /etc/php/8.2/fpm/pool.d/www.conf \
    && curl -fsSL https://wordpress.org/wordpress-7.1.5.tar.gz \
       -o /tmp/wordpress.tar.gz \
    && echo '053857d980eaee8702c617c685948becb9be2523ba0dcbc98e4dbb2300367c79  /tmp/wordpress.tar.gz' \
       | sha256sum -c - \
    && tar -xzf /tmp/wordpress.tar.gz --strip-components=1 -C /usr/src/wordpress \
    && rm /tmp/wordpress.tar.gz \
    && curl -fsSL https://github.com/wp-cli/wp-cli/releases/download/v3.0.1/wp-cli-3.0.1.phar \
       -o /usr/local/bin/wp \
    && echo '9fa301a5a49818abc77f5a0c70656978487cefc53150c1abc3ac2562d733a161  /usr/local/bin/wp' \
       | sha256sum -c - \
    && chmod 0755 /usr/local/bin/wp

COPY --chmod=755 tools/entrypoint.sh /usr/local/bin/inception-wordpress

WORKDIR /var/www/html
ENTRYPOINT ["/usr/local/bin/inception-wordpress"]
