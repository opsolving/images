ARG BASE_IMAGE=opsolving/alpine:3.25
FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.base.name="docker.io/opsolving/alpine:3.25"
USER root
ENV GO_VERSION=1.26.12 \
    GOROOT=/opt/opsolving/go \
    GOPATH=/opt/opsolving/gopath \
    PATH="/opt/opsolving/go/bin:/opt/opsolving/gopath/bin:${PATH}"
RUN --mount=type=bind,source=shared/install.sh,target=/install.sh sh /install.sh 1.26.12 625e6b3f7170876645a980a9c5813c1bba8b3182ba2d06f002b8dcbb599b9f1f

WORKDIR /opt/opsolving/app
USER 1000:1000
CMD ["go", "version"]
