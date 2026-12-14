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
    fi
    phpize
    ./configure --with-php-config="$prefix/bin/php-config"
    make -s -j"$jobs"
    make install
    echo "extension=$name.so" > "$prefix/etc/conf.d/20-$name.ini"
)

extension "$@"
