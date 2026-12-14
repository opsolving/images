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
    # On merged-/usr systems /lib may match only a dpkg diversion notice.
    # Retry the canonical path when the lookup returned no package owner.
    owner() {
        dpkg-query -S "$1" 2>/dev/null | awk -F: '
            /^[a-z0-9][a-z0-9+.-]*:/ { print $1; found=1 }
            END { if (!found) exit 1 }'
    }
    while read -r lib; do
        owner "$lib" || owner "$(readlink -f "$lib")" || {
            echo "No runtime package found for $lib" >&2
            exit 1
        }
    done < /tmp/libs > /tmp/owners
    sort -u /tmp/owners > /runtime-packages
fi
test -s /runtime-packages
