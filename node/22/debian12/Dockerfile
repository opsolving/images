ARG BASE_IMAGE=opsolving/debian:12
FROM node:22.24.0-bookworm-slim@sha256:bb1bfa8eeb0ecbb463fc52f1b689d147b73f53cc57ab6cf0d22eb27504e27070 AS upstream

FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.base.name="docker.io/opsolving/debian:12"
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
