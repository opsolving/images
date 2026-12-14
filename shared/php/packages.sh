#!/bin/sh
set -eu
prefix=/opt/opsolving/php
# Keep the runtime independent of the compiler and development packages.
rm -rf "$prefix/include" "$prefix/lib/php/build" "$prefix/php"
rm -f "$prefix/bin/phpize" "$prefix/bin/php-config"
strip "$prefix/bin/php" "$prefix/sbin/php-fpm"
find "$prefix/lib" -name '*.so' -exec strip --strip-unneeded {} +
if [ -f /etc/alpine-release ]; then
    scanelf -nBRF '%n' "$prefix" | tr ',' '\n' | awk 'NF { print "so:" $1 }' | sort -u > /runtime-packages
else
    find "$prefix" -type f \( -name php -o -name php-fpm -o -name '*.so' \) \
        -exec ldd {} \; | awk '/=> \// { print $3 }' | sort -u > /tmp/libs
    while read -r lib; do
        dpkg-query -S "$lib" 2>/dev/null || dpkg-query -S "$(readlink -f "$lib")"
    done < /tmp/libs > /tmp/owners
    # dpkg-query can print diversion notices before the actual owner.
    awk -F: '/^[a-z0-9][a-z0-9+.-]*:/ { print $1 }' /tmp/owners | sort -u > /runtime-packages
fi
test -s /runtime-packages
