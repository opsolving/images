ARG BASE_IMAGE=opsolving/debian:13
FROM node:22.24.0-trixie-slim@sha256:8aab0e10f343ab58893adc2250a47ec2bd1d3bf0d255e2d971a3045abbaea4e1 AS upstream

FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.base.name="docker.io/opsolving/debian:13"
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
