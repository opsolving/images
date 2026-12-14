FROM opsolving/alpine:3.24 AS builder
USER root
WORKDIR /build
COPY shared/php/deps.sh ./
RUN sh deps.sh
RUN apk add --no-cache gettext-dev gnu-libiconv-dev
COPY shared/php/build.sh ./
ARG BUILD_JOBS=4
RUN sh build.sh 8.6.0 5f84beaa3d763aee1e4feed99bf54ec692c383b322e25626807b589238c3a087
COPY shared/php/extension.sh ./
RUN sh extension.sh apcu https://codeload.github.com/krakjoe/apcu/tar.gz/5f76aa6322da038885e4eeb2b59f9708a4266206 e822ea0fc52a9b68b7e0a84b3c984ce00ed9c7db6cbd54fc077299e3f0afb370
RUN sh extension.sh imagick 3.8.1 3a3587c0a524c17d0dad9673a160b90cd776e836838474e173b549ed864352ee
RUN sh extension.sh memcached 3.4.0 c163434eb0da97c8f45c7ad41d979d381f8b81c49402b1b90b063987fb37972e
RUN sh extension.sh redis 6.3.0 0d5141f634bd1db6c1ddcda053d25ecf2c4fc1c395430d534fd3f8d51dd7f0b5
COPY shared/php/packages.sh ./
RUN sh packages.sh

FROM opsolving/alpine:3.24
USER root
ENV PHP_HOME=/opt/opsolving/php \
    PATH="/opt/opsolving/php/bin:/opt/opsolving/php/sbin:${PATH}" \
    PHP_VERSION=8.6.0
LABEL org.opencontainers.image.base.name="docker.io/opsolving/alpine:3.24"
COPY --from=builder /runtime-packages /runtime-packages
RUN --mount=type=bind,source=shared/php/runtime.sh,target=/runtime.sh sh /runtime.sh
COPY --from=builder /opt/opsolving/php/bin/php /opt/opsolving/php/bin/php
COPY --from=builder /opt/opsolving/php/lib/ /opt/opsolving/php/lib/
COPY --from=builder /opt/opsolving/php/etc/php.ini /opt/opsolving/php/etc/php.ini
COPY --from=builder /opt/opsolving/php/etc/conf.d/ /opt/opsolving/php/etc/conf.d/
COPY shared/php/opsolving.ini /opt/opsolving/php/etc/conf.d/99-opsolving.ini
COPY --from=composer:2@sha256:7300b1d7254fa3d1db0d6b30f006f7898fc768f28db6720607cb66e59566032f /usr/bin/composer /opt/opsolving/php/bin/composer
COPY --chmod=755 shared/php/entrypoint /opt/opsolving/php/bin/entrypoint
COPY --from=builder /opt/opsolving/php/sbin/php-fpm /opt/opsolving/php/sbin/php-fpm
COPY shared/php/php-fpm.conf /opt/opsolving/php/etc/php-fpm.conf
COPY shared/php/www.conf /opt/opsolving/php/etc/php-fpm.d/www.conf
EXPOSE 9000
STOPSIGNAL SIGQUIT

WORKDIR /opt/opsolving/app
USER 1000:1000
ENTRYPOINT ["/opt/opsolving/php/bin/entrypoint"]
CMD ["php-fpm", "-F"]
