#!/usr/bin/env bash
set -euo pipefail

image=${1:?Usage: smoke.sh IMAGE ARCH}
arch=${2:?Missing architecture}
IFS=- read -r version variant base <<< "${image##*:}"
run=(docker run --rm --pull=never --platform "linux/$arch" --network none)
# shellcheck disable=SC2016
"${run[@]}" -e EXPECT_BASE="$base" -e EXPECT_VERSION="$version" -e EXPECT_VARIANT="$variant" "$image" bash -euc '
    source /etc/os-release
    [[ "$ID$VERSION_ID" == "$EXPECT_BASE" || "$ID$VERSION_ID" == "$EXPECT_BASE".* ]]
    [[ $(id -u):$(id -g) == 1000:1000 && $(id -un) == opsolving ]]
    [[ $PWD == /opt/opsolving/app && -w $PWD ]]
    [[ $(command -v php) == /opt/opsolving/php/bin/php ]]
    [[ $PHP_VERSION == "$EXPECT_VERSION".* && $(php -r "echo PHP_VERSION;") == "$PHP_VERSION" ]]
    [[ $(php-config --version) == "$PHP_VERSION" ]]
    [[ -s $(php-config --include-dir)/main/php.h && -x "$PHP_HOME/bin/phpize" ]]
    [[ -s "$PHP_HOME/lib/php/build/phpize.m4" ]]
    composer --version --no-interaction
    if [[ $EXPECT_VARIANT == fpm ]]; then
        php-fpm -t
    else
        ! command -v php-fpm || exit 1
    fi
'
"${run[@]}" -i "$image" php <<'PHP'
<?php
$required = 'amqp mongodb rdkafka igbinary msgpack apcu bcmath bz2 calendar curl dom exif fileinfo ftp gd gettext gmp imagick intl ldap mbstring memcached mysqli pcntl pdo_mysql pdo_pgsql pdo_sqlite pgsql posix redis shmop SimpleXML soap sockets sodium sqlite3 sysvmsg sysvsem sysvshm xml xsl zip';
foreach (array_merge(explode(' ', $required), ['Zend OPcache']) as $module) {
    if (!extension_loaded($module)) throw new RuntimeException("Missing $module");
}
foreach ([AMQPConnection::class, MongoDB\Driver\Manager::class, RdKafka\Conf::class] as $client) {
    if (!class_exists($client, false)) throw new RuntimeException("Missing $client");
}
$sample = ['key' => [42, true, 'hello']];
if (igbinary_unserialize(igbinary_serialize($sample)) !== $sample ||
    msgpack_unpack(msgpack_pack($sample)) !== $sample) {
    throw new RuntimeException('Serializer round trip failed');
}
if (!Memcached::HAVE_IGBINARY || !Memcached::HAVE_MSGPACK ||
    !defined('Redis::SERIALIZER_IGBINARY') || !defined('Redis::SERIALIZER_MSGPACK')) {
    throw new RuntimeException('Missing Redis or Memcached serializer support');
}
if (!in_array('PNG', Imagick::queryFormats('PNG'), true)) throw new RuntimeException('Imagick PNG unavailable');
echo PHP_VERSION, " modules OK\n";
PHP
if [[ $variant == fpm ]]; then
    cid=$(docker run --detach --pull=never --network none --platform "linux/$arch" "$image")
    trap 'docker rm -f "$cid" >/dev/null' EXIT
    for _ in {1..15}; do
        if docker exec "$cid" php -r 'exit(@fsockopen("127.0.0.1",9000) ? 0 : 1);'; then
            echo "PHP-FPM ready on 9000"
            exit 0
        fi
        sleep 1
    done
    docker logs "$cid"
    exit 1
fi
