ARG BASE_IMAGE=opsolving/alpine:3.25
FROM node:22.24.0-alpine3.25@sha256:2dcba0c1231f6aeb65339ab6c76a46f4c1e5f697de5a48243abdcbf50edbc498 AS upstream

FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.base.name="docker.io/opsolving/alpine:3.25"
USER root
ENV NODE_VERSION=22.24.0 \
    NPM_CONFIG_PREFIX=/opt/opsolving/.local \
    PATH="/opt/opsolving/node/bin:/opt/opsolving/.local/bin:${PATH}"
COPY --from=upstream /usr/local/bin/node /opt/opsolving/node/bin/node
COPY --from=upstream /usr/local/lib/node_modules/npm /opt/opsolving/node/lib/node_modules/npm
RUN --mount=type=bind,source=shared/setup.sh,target=/setup.sh sh /setup.sh

WORKDIR /opt/opsolving/app
USER 1000:1000
CMD ["node"]
