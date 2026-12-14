# Opsolving PHP images

Each directory is named `php-<series>-<variant>-<base>`. The corresponding
Docker Hub tags are `opsolving/php:<series>-<variant>-<base>` and
`opsolving/php:<patch>-<variant>-<base>`. Both end with the base image name.

| PHP series | Pinned release | Variants |
| --- | --- | --- |
| 8.2 | 8.2.36 | CLI, FPM |
| 8.3 | 8.3.37 | CLI, FPM |
| 8.4 | 8.4.28 | CLI, FPM |
| 8.5 | 8.5.13 | CLI, FPM |
| 8.6 | 8.6.0 | CLI, FPM |

| Suffix | Parent | Example tag |
| --- | --- | --- |
| debian12 | `opsolving/debian:12` | `opsolving/php:8.2-cli-debian12` |
| debian13 | `opsolving/debian:13` | `opsolving/php:8.5-fpm-debian13` |
| alpine3.24 | `opsolving/alpine:3.24` | `opsolving/php:8.4-cli-alpine3.24` |
| alpine3.25 | `opsolving/alpine:3.25` | `opsolving/php:8.6.0-fpm-alpine3.25` |

## Use an image

```dockerfile
FROM opsolving/php:8.5-fpm-debian13
COPY --chown=1000:1000 . .
```

The working directory is `/opt/opsolving/app` and the runtime user is
`opsolving` (1000:1000). PHP, Composer 2 and the entrypoint are installed
under `/opt/opsolving/php`. Add PHP settings in
`/opt/opsolving/php/etc/conf.d/`. The base image sets UTC.

FPM runs in the foreground on TCP port 9000. Connect a FastCGI client on a
private network. The web server must pass the script path as seen by FPM.
The FPM image also includes PHP CLI. The CLI image defaults to `php -a`.
Override its command for workers or scheduled jobs.

Both variants include OPcache, APCu, Redis, Memcached, Imagick, GD, PDO
drivers for MySQL, PostgreSQL and SQLite, LDAP, Intl, XML and ZIP.
RabbitMQ (AMQP), MongoDB and Kafka (rdkafka) client extensions are included.
Redis and Memcached support both igbinary and MessagePack serialization.
The images do not run any database, broker or cache services.
See [smoke tests](tests/smoke.sh) for the required modules.

## Build from the repository root

```bash
tag=8.5-fpm-debian13
docker buildx build --platform linux/amd64 --load -f "php-$tag/Dockerfile" -t "local/php:$tag" .
tests/smoke.sh "local/php:$tag" amd64
```

Each Dockerfile pins the PHP source version and SHA-256. CLI and FPM share
the same compilation stage for a given series and base. Shared scripts live
in [shared/php](shared/php). The compiler and development headers remain in
the builder. For compatibility with PHP API changes, PHP 8.5 uses igbinary 3.2.17RC1.
PHP 8.6 uses Redis 6.4.0RC3 and pinned upstream revisions of APCu,
igbinary, MessagePack and Memcached. The Dockerfiles include the exact
source revisions and checksums. Use `--build-arg BUILD_JOBS=2` to limit parallel compilation.

## GitHub Actions

The PHP images workflow builds 20 pairs of CLI and FPM images for native
Linux amd64 only, with up to 20 pairs in parallel. Each publishing job
exports intermediate layers to `opsolving/php:buildcache-<series>-<base>`.
These tags contain BuildKit cache data and cannot run as containers.
CLI and FPM share one builder per job. Manual dispatch can select one PHP series and base.
Pull requests, pushes to `codex/test-*` and default manual runs only test. Pushes to main affecting PHP,
weekly Monday runs and manual runs on main with publication enabled publish
both tag forms after CLI and FPM pass on amd64. No unsuffixed tag is published.

Set the Actions secret `DOCKER_HUB_TOKEN` with write access to
`opsolving/php`. Set `DOCKER_HUB_USERNAME` if the token owner differs from
`opsolving`. The [base images](https://github.com/opsolving/base-images)
are maintained separately.
