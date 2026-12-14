#!/usr/bin/env bash
# Install a minimal external module in a disposable container as a downstream builder would.
set -euo pipefail
docker run --rm --pull=never --user 0:0 -i "$1" sh -eu <<'SCRIPT'
if [ -f /etc/alpine-release ]; then
    apk add --no-cache autoconf build-base pkgconf
else
    apt-get update -qq
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends autoconf build-essential pkg-config
fi
cd "$(mktemp -d)"
cat > config.m4 <<'M4'
PHP_ARG_ENABLE([probe], [whether to enable probe], [AS_HELP_STRING([--enable-probe], [Build probe])], [yes])
PHP_NEW_EXTENSION([probe], [probe.c], [$ext_shared])
M4
cat > probe.c <<'C'
#include "php.h"
zend_module_entry probe_module_entry = {
    STANDARD_MODULE_HEADER, "probe", NULL, NULL, NULL, NULL, NULL, NULL, "1.0", STANDARD_MODULE_PROPERTIES
};
ZEND_GET_MODULE(probe)
C
phpize
./configure --enable-probe --with-php-config="$(command -v php-config)"
make -s -j2
make install
php -d extension=probe.so -r 'exit(extension_loaded("probe") ? 0 : 1);'
SCRIPT
