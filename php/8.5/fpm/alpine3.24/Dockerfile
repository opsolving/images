ARG BASE_IMAGE=opsolving/alpine:3.24
FROM ${BASE_IMAGE} AS builder
USER root
WORKDIR /build
COPY shared/deps.sh ./
RUN sh deps.sh
RUN apk add --no-cache gettext-dev gnu-libiconv-dev
COPY shared/build.sh ./
ARG BUILD_JOBS=4
RUN sh build.sh 8.5.13 607602acaf0c3061818e9916ec44a058e8b3d43959a83862b9cd3ec7bf5b785f
COPY shared/extension.sh ./
RUN sh extension.sh apcu 5.1.28 ca9c1820810a168786f8048a4c3f8c9e3fd941407ad1553259fb2e30b5f057bf
RUN sh extension.sh imagick 3.8.1 3a3587c0a524c17d0dad9673a160b90cd776e836838474e173b549ed864352ee
RUN sh extension.sh amqp 2.3.0 05120c822763743d5f2d527d9a57e6d570f00004f21872afc052d098ed0b621a --with-amqp
RUN sh extension.sh mongodb 2.5.10 59a303f897de8cd865f0704ae35cc07ea7dec5b7f59cc674e0e4a2ca79cc4e12
RUN sh extension.sh rdkafka 6.0.5 0af6b665c963c8c7d1109cec738034378d9c8863cbf612c0bd3235e519a708f1 --with-rdkafka
RUN sh extension.sh igbinary 3.2.17RC1 91da821443db125282a6aea039f24588dd28ff5d71e8187f6ecc41165bceafbc
RUN sh extension.sh msgpack 3.0.1 e30be355ab79aaea4568692fbd6073fd7c7f50ea8d3cf12edce40fc0c921d868
RUN sh extension.sh memcached 3.4.0 c163434eb0da97c8f45c7ad41d979d381f8b81c49402b1b90b063987fb37972e \
    --enable-memcached-igbinary --enable-memcached-msgpack
RUN sh extension.sh redis 6.3.0 0d5141f634bd1db6c1ddcda053d25ecf2c4fc1c395430d534fd3f8d51dd7f0b5 \
    --enable-redis-igbinary --enable-redis-msgpack
COPY shared/packages.sh ./
RUN sh packages.sh

FROM ${BASE_IMAGE}
USER root
ENV PHP_HOME=/opt/opsolving/php \
    PATH="/opt/opsolving/php/bin:/opt/opsolving/php/sbin:${PATH}" \
    PHP_VERSION=8.5.13
LABEL org.opencontainers.image.base.name="docker.io/opsolving/alpine:3.24"
COPY --from=builder /runtime-packages /runtime-packages
RUN --mount=type=bind,source=shared/runtime.sh,target=/runtime.sh sh /runtime.sh
COPY --from=builder /opt/opsolving/php/bin/ /opt/opsolving/php/bin/
COPY --from=builder /opt/opsolving/php/include/ /opt/opsolving/php/include/
COPY --from=builder /opt/opsolving/php/lib/ /opt/opsolving/php/lib/
COPY --from=builder /opt/opsolving/php/etc/php.ini /opt/opsolving/php/etc/php.ini
COPY --from=builder /opt/opsolving/php/etc/conf.d/ /opt/opsolving/php/etc/conf.d/
COPY shared/opsolving.ini /opt/opsolving/php/etc/conf.d/99-opsolving.ini
COPY --from=composer:2@sha256:7300b1d7254fa3d1db0d6b30f006f7898fc768f28db6720607cb66e59566032f /usr/bin/composer /opt/opsolving/php/bin/composer
COPY --chmod=755 shared/entrypoint /opt/opsolving/php/bin/entrypoint
COPY --from=builder /opt/opsolving/php/sbin/php-fpm /opt/opsolving/php/sbin/php-fpm
COPY shared/php-fpm.conf /opt/opsolving/php/etc/php-fpm.conf
COPY shared/www.conf /opt/opsolving/php/etc/php-fpm.d/www.conf
EXPOSE 9000
STOPSIGNAL SIGQUIT

WORKDIR /opt/opsolving/app
USER 1000:1000
ENTRYPOINT ["/opt/opsolving/php/bin/entrypoint"]
CMD ["php-fpm", "-F"]
