ARG BASE_IMAGE=opsolving/alpine:3.25
FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.base.name="docker.io/opsolving/alpine:3.25"
USER root
ENV GO_VERSION=1.27.5 \
    GOROOT=/opt/opsolving/go \
    GOPATH=/opt/opsolving/gopath \
    PATH="/opt/opsolving/go/bin:/opt/opsolving/gopath/bin:${PATH}"
RUN --mount=type=bind,source=shared/install.sh,target=/install.sh sh /install.sh 1.27.5 174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91

WORKDIR /opt/opsolving/app
USER 1000:1000
CMD ["go", "version"]
