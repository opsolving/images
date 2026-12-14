ARG BASE_IMAGE=opsolving/alpine:3.24
FROM ${BASE_IMAGE} AS builder
USER root
WORKDIR /build
COPY shared/deps.sh ./
RUN sh deps.sh
RUN apk add --no-cache gettext-dev gnu-libiconv-dev
COPY shared/build.sh ./
ARG BUILD_JOBS=4
RUN sh build.sh 8.6.0 5f84beaa3d763aee1e4feed99bf54ec692c383b322e25626807b589238c3a087
COPY shared/extension.sh ./
RUN sh extension.sh apcu https://codeload.github.com/krakjoe/apcu/tar.gz/5f76aa6322da038885e4eeb2b59f9708a4266206 e822ea0fc52a9b68b7e0a84b3c984ce00ed9c7db6cbd54fc077299e3f0afb370
RUN sh extension.sh imagick 3.8.1 3a3587c0a524c17d0dad9673a160b90cd776e836838474e173b549ed864352ee
RUN sh extension.sh amqp 2.3.0 05120c822763743d5f2d527d9a57e6d570f00004f21872afc052d098ed0b621a --with-amqp
RUN sh extension.sh mongodb 2.5.10 59a303f897de8cd865f0704ae35cc07ea7dec5b7f59cc674e0e4a2ca79cc4e12
RUN sh extension.sh rdkafka 6.0.5 0af6b665c963c8c7d1109cec738034378d9c8863cbf612c0bd3235e519a708f1 --with-rdkafka
RUN sh extension.sh igbinary https://codeload.github.com/igbinary/igbinary/tar.gz/938c05d3eb953663b20f4bcc7ca5b4cafb249b52 b7d0b2f7062f3d06d227a687c9b271df84657e306cf6e444458751c489f422e6
RUN sh extension.sh msgpack https://codeload.github.com/msgpack/msgpack-php/tar.gz/4a6890850a9065f9a211951df4fc39c5a4c498ab 57eb27e850211377a1bd04098e1e900608ac38f05bf94cdda4ae44adbb4c691a
RUN sh extension.sh memcached https://codeload.github.com/php-memcached-dev/php-memcached/tar.gz/0b52d3657140750fa0eddd20cdbfc6edc8fbdadd 464238bc82b70dde84b8ae40bf4bb466281b976e545fd67b8ab2af83bd0b1448 \
    --enable-memcached-igbinary --enable-memcached-msgpack
RUN sh extension.sh redis 6.4.0RC3 c5d77fdc847ace8168e5aa6167257d0c5fd0e4eda12c27477733f1548fd98b92 \
    --enable-redis-igbinary --enable-redis-msgpack
COPY shared/packages.sh ./
RUN sh packages.sh

FROM ${BASE_IMAGE}
USER root
ENV PHP_HOME=/opt/opsolving/php \
    PATH="/opt/opsolving/php/bin:/opt/opsolving/php/sbin:${PATH}" \
    PHP_VERSION=8.6.0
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
