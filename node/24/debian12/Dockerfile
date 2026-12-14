ARG BASE_IMAGE=opsolving/debian:12
FROM node:24.24.0-bookworm-slim@sha256:115c0283a4266dd3efe6c0cd3841738842d8fd66fb8b4fd2eebbaee2ff7d27b8 AS upstream

FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.base.name="docker.io/opsolving/debian:12"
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
