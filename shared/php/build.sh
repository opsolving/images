#!/bin/sh
set -eu

version=$1
checksum=$2
shift 2
jobs=${BUILD_JOBS:-2}
prefix=/opt/opsolving/php
export PATH="$prefix/bin:$PATH"

if [ -f /etc/alpine-release ]; then
    export CFLAGS="-O2 -std=gnu17 -fstack-protector-strong"
    export CXXFLAGS="-O2 -fstack-protector-strong"
else
    set -- "$@" --with-libdir="lib/$(dpkg-architecture -qDEB_HOST_MULTIARCH)"
fi

fetch() {
    curl -fsSL --retry 4 "$1" -o /tmp/source
    echo "$2  /tmp/source" | sha256sum -c -
}

mkdir -p /build/php "$prefix/etc/conf.d"
cd /build/php
fetch "https://www.php.net/distributions/php-$version.tar.xz" "$checksum"
tar -xJf /tmp/source --strip-components=1
./configure \
    --prefix="$prefix" --with-config-file-path="$prefix/etc" \
    --with-config-file-scan-dir="$prefix/etc/conf.d" \
    --enable-fpm --with-fpm-user=opsolving --with-fpm-group=opsolving \
    --disable-cgi --disable-phpdbg --without-pear --enable-cli \
    --with-openssl --with-curl --with-readline --with-zlib --with-bz2 --with-zip \
    --enable-mysqlnd --with-pdo-mysql=mysqlnd --with-mysqli=mysqlnd \
    --with-pdo-pgsql --with-pgsql --with-pdo-sqlite --with-sqlite3 \
    --enable-gd --with-freetype --with-jpeg --with-webp --enable-exif \
    --enable-bcmath --with-gmp --enable-intl --enable-mbstring --with-gettext \
    --enable-soap --with-xsl --enable-sockets --enable-ftp --enable-pcntl \
    --enable-shmop --enable-sysvmsg --enable-sysvsem --enable-sysvshm \
    --enable-calendar --with-sodium --with-ldap --with-password-argon2 "$@"
make -s -j"$jobs"
make install
case "$version" in
    8.2.*|8.3.*|8.4.*) echo 'zend_extension=opcache.so' > "$prefix/etc/conf.d/10-opcache.ini" ;;
esac
cp php.ini-production "$prefix/etc/php.ini"
# Keep compiler output and sources out of the exported BuildKit cache.
cd /build
rm -rf /build/php /tmp/source
