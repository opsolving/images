ARG BASE_IMAGE=opsolving/alpine:3.25
FROM ${BASE_IMAGE} AS builder
USER root
WORKDIR /build
COPY shared/build.sh /build.sh
RUN sh /build.sh 3.14.11 700b6544c39dab58dcde2d9358e77a3408995aa1bf9fa6eb51105432fe4e6335

FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.base.name="docker.io/opsolving/alpine:3.25"
USER root
ENV PYTHON_VERSION=3.14.11 \
    PIP_NO_CACHE_DIR=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/opsolving/python/bin:/opt/opsolving/.local/bin:${PATH}"
RUN --mount=type=bind,source=shared/runtime.sh,target=/runtime.sh sh /runtime.sh
COPY --from=builder /opt/opsolving/python /opt/opsolving/python

WORKDIR /opt/opsolving/app
USER 1000:1000
CMD ["python3"]
