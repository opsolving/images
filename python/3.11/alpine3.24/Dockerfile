ARG BASE_IMAGE=opsolving/alpine:3.24
FROM ${BASE_IMAGE} AS builder
USER root
WORKDIR /build
COPY shared/build.sh /build.sh
RUN sh /build.sh 3.11.18 9120e0a653868f6e3698d36cdd99e5a58903ec9469e448f21d98f7b16d8fa290

FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.base.name="docker.io/opsolving/alpine:3.24"
USER root
ENV PYTHON_VERSION=3.11.18 \
    PIP_NO_CACHE_DIR=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/opsolving/python/bin:/opt/opsolving/.local/bin:${PATH}"
RUN --mount=type=bind,source=shared/runtime.sh,target=/runtime.sh sh /runtime.sh
COPY --from=builder /opt/opsolving/python /opt/opsolving/python

WORKDIR /opt/opsolving/app
USER 1000:1000
CMD ["python3"]
