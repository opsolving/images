ARG BASE_IMAGE=opsolving/alpine:3.25
FROM ${BASE_IMAGE} AS builder
USER root
WORKDIR /build
COPY shared/build.sh /build.sh
RUN sh /build.sh 3.15.3 56662f9aa410e0477977b21dcda5f81884e5e0083c915e7259d2f4ccde4fb1a8

FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.base.name="docker.io/opsolving/alpine:3.25"
USER root
ENV PYTHON_VERSION=3.15.3 \
    PIP_NO_CACHE_DIR=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/opsolving/python/bin:/opt/opsolving/.local/bin:${PATH}"
RUN --mount=type=bind,source=shared/runtime.sh,target=/runtime.sh sh /runtime.sh
COPY --from=builder /opt/opsolving/python /opt/opsolving/python

WORKDIR /opt/opsolving/app
USER 1000:1000
CMD ["python3"]
