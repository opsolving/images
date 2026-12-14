ARG BASE_IMAGE=opsolving/alpine:3.24
FROM ${BASE_IMAGE} AS builder
USER root
WORKDIR /build
COPY shared/build.sh /build.sh
RUN sh /build.sh 3.13.18 abb0102e6d4ae027509bcb82327d9dd85515b44a3ba8ad538cfc5e9847029f68

FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.base.name="docker.io/opsolving/alpine:3.24"
USER root
ENV PYTHON_VERSION=3.13.18 \
    PIP_NO_CACHE_DIR=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/opsolving/python/bin:/opt/opsolving/.local/bin:${PATH}"
RUN --mount=type=bind,source=shared/runtime.sh,target=/runtime.sh sh /runtime.sh
COPY --from=builder /opt/opsolving/python /opt/opsolving/python

WORKDIR /opt/opsolving/app
USER 1000:1000
CMD ["python3"]
