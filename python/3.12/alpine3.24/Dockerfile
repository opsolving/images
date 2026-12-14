ARG BASE_IMAGE=opsolving/alpine:3.24
FROM ${BASE_IMAGE} AS builder
USER root
WORKDIR /build
COPY shared/build.sh /build.sh
RUN sh /build.sh 3.12.16 b5796915dc45ff745cfb4e990a7e7c93d6f546328a102ce31448d69ebc37575c

FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.base.name="docker.io/opsolving/alpine:3.24"
USER root
ENV PYTHON_VERSION=3.12.16 \
    PIP_NO_CACHE_DIR=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/opsolving/python/bin:/opt/opsolving/.local/bin:${PATH}"
RUN --mount=type=bind,source=shared/runtime.sh,target=/runtime.sh sh /runtime.sh
COPY --from=builder /opt/opsolving/python /opt/opsolving/python

WORKDIR /opt/opsolving/app
USER 1000:1000
CMD ["python3"]
