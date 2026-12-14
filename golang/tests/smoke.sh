#!/usr/bin/env bash
set -euo pipefail
docker run --rm -i --pull=never --network none "$1" sh -eu <<'SCRIPT'
test "$(go env GOVERSION)" = "go$GO_VERSION"
test "$(go env GOROOT)" = /opt/opsolving/go
go mod init example.org/probe
echo 'package main; import "fmt"; func main() {fmt.Println("ok")}' > main.go
gofmt -w main.go
go build -trimpath -o /tmp/probe .
test "$(/tmp/probe)" = ok
SCRIPT
