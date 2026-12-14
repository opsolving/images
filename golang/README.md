# Go builders

The Go 1.26.12 and 1.27.5 toolchains are installed in `/opt/opsolving/go`
from checksum-pinned Linux AMD64 archives. GOPATH is `/opt/opsolving/gopath`.
The compiler, standard library sources and gofmt are retained for downstream builds.
For modules using cgo or direct VCS access, add the required C toolchain,
development libraries or Git in the build stage.

```dockerfile
FROM opsolving/golang:1.27-debian13 AS build
COPY --chown=1000:1000 . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /tmp/service .

FROM opsolving/debian:13
COPY --from=build /tmp/service /opt/opsolving/app/service
CMD ["./service"]
```

This keeps the Go SDK out of the application image.
[CI smoke test](tests/smoke.sh) builds and runs a Go module without the network.
