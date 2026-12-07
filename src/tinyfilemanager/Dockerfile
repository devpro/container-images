FROM php:7.4.26-apache-buster

# points to the archive mirror, because Buster is end of life and its mirrors are gone
RUN sed -i 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' /etc/apt/sources.list && \
    sed -i 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' /etc/apt/sources.list && \
    sed -i '/buster-updates/d' /etc/apt/sources.list && \
    apt-get update && apt-get install -y libzip-dev zip curl jq \
    && docker-php-ext-install zip \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /var/www/html

# Last commit before the CVE-2021-40964 patch (PR #636) was merged
# This is functionally equivalent to "2.4.6"
ARG VULNERABLE_COMMIT=c1718ff4c5569ecd7e2c062aa6236def7ba28614
ARG VULNERABLE_SHA256=7d912a1e78185cb3863194d32c679a345756686acb015f05db85ff5dea99491b
RUN curl -fsSL \
  "https://raw.githubusercontent.com/prasathmani/tinyfilemanager/${VULNERABLE_COMMIT}/tinyfilemanager.php" \
  -o index.php \
  && echo "${VULNERABLE_SHA256}  index.php" | sha256sum -c -

RUN mkdir -p /var/www/html/data && \
    chown -R www-data:www-data /var/www/html && \
    chmod -R 755 /var/www/html
