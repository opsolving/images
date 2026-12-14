#!/bin/sh
set -eu
if [ -f /etc/alpine-release ]; then
    apk add --no-cache autoconf build-base pkgconf linux-headers pax-utils xz \
        argon2-dev bzip2-dev curl-dev freetype-dev gmp-dev icu-dev libjpeg-turbo-dev \
        rabbitmq-c-dev librdkafka-dev \
        openldap-dev imagemagick-dev libmemcached-dev libevent-dev oniguruma-dev \
        libpng-dev libpq-dev readline-dev cyrus-sasl-dev libsodium-dev sqlite-dev \
        openssl-dev libwebp-dev libxml2-dev libxslt-dev libzip-dev zlib-dev
else
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        autoconf build-essential pkg-config xz-utils libargon2-dev libbz2-dev \
        libcurl4-openssl-dev libevent-dev libfreetype6-dev libgmp-dev libicu-dev \
        librabbitmq-dev librdkafka-dev \
        libjpeg-dev libldap-dev libmagickwand-dev libmemcached-dev libonig-dev \
        libpng-dev libpq-dev libreadline-dev libsasl2-dev libsodium-dev libsqlite3-dev \
        libssl-dev libwebp-dev libxml2-dev libxslt1-dev libzip-dev zlib1g-dev
fi
