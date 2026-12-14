ARG BASE_IMAGE=opsolving/alpine:3.25
FROM node:24.24.0-alpine3.25@sha256:0b019592717d952c939500c73f855a8441f7b6d0b9ad4b4cdcaf086c7de477c4 AS upstream

FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.base.name="docker.io/opsolving/alpine:3.25"
USER root
ENV NODE_VERSION=24.24.0 \
    NPM_CONFIG_PREFIX=/opt/opsolving/.local \
    PATH="/opt/opsolving/node/bin:/opt/opsolving/.local/bin:${PATH}"
COPY --from=upstream /usr/local/bin/node /opt/opsolving/node/bin/node
COPY --from=upstream /usr/local/lib/node_modules/npm /opt/opsolving/node/lib/node_modules/npm
RUN --mount=type=bind,source=shared/setup.sh,target=/setup.sh sh /setup.sh

WORKDIR /opt/opsolving/app
USER 1000:1000
CMD ["node"]
