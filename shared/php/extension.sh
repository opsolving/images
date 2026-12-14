#!/bin/sh
set -eu
prefix=/opt/opsolving/php
export PATH="$prefix/bin:$PATH"
jobs=${BUILD_JOBS:-2}
if [ -f /etc/alpine-release ]; then
    export CFLAGS="-O2 -std=gnu17 -fstack-protector-strong"
fi

fetch() {
    curl -fsSL --retry 4 "$1" -o /tmp/source
    echo "$2  /tmp/source" | sha256sum -c -
}

extension() (
    name=$1
    release=$2
    mkdir "/build/$name"
    cd "/build/$name"
    case "$release" in
        https://codeload.github.com/*) fetch "$release" "$3" ;;
        *) fetch "https://pecl.php.net/get/$name-$release.tgz" "$3" ;;
    esac
    tar -xzf /tmp/source --strip-components=1
    # PHP 8.6 removed the XtOffsetOf alias used by older PECL releases.
    if [ "$(php-config --vernum)" -ge 80600 ]; then
        export CPPFLAGS="-DXtOffsetOf=offsetof"
        if [ "$name" = rdkafka ] && [ "$release" = 6.0.5 ]; then
            # Expand the PHP 8.5 Zend macros removed in PHP 8.6.
            sed -i 's/zval_dtor(/zval_ptr_dtor_nogc(/g' metadata_*.c
            sed -i 's/EMPTY_SWITCH_DEFAULT_CASE();/default: ZEND_UNREACHABLE(); break;/' rdkafka.c
        fi
    fi
    phpize
    shift 3
    ./configure --with-php-config="$prefix/bin/php-config" "$@"
    make -s -j"$jobs"
    make install
    cd /build
    rm -rf "/build/$name" /tmp/source
    # Both cache clients need the serializers loaded before their own modules.
    case "$name" in
        igbinary|msgpack) priority=15 ;;
        *) priority=20 ;;
    esac
    echo "extension=$name.so" > "$prefix/etc/conf.d/$priority-$name.ini"
)

extension "$@"
