# Opsolving PHP images

Each Dockerfile lives in `php/<series>/<variant>/<base>/`. The corresponding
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

## Build layout

The build context is this `php/` directory. For example, the
[PHP 8.5 FPM Dockerfile on Debian 13](8.5/fpm/debian13/Dockerfile) produces
`opsolving/php:8.5-fpm-debian13` and `opsolving/php:8.5.13-fpm-debian13`.

Each Dockerfile pins the PHP source version and SHA-256. CLI and FPM share
the same compilation stage for a given series and base. Shared scripts live
in [shared](shared/). The runtime includes phpize, php-config, headers and PHP build macros.
The C toolchain stays in the builder. For compatibility with PHP API changes, PHP 8.5 uses igbinary 3.2.17RC1.
PHP 8.6 uses Redis 6.4.0RC3 and pinned upstream revisions of APCu,
igbinary, MessagePack and Memcached. The Dockerfiles include the exact
source revisions and checksums. Use `--build-arg BUILD_JOBS=2` to limit parallel compilation.

## Adding an extension

Use a builder on the exact same image version and base as the final stage.
Install autoconf, build-essential and pkg-config on Debian, or autoconf,
build-base and pkgconf on Alpine, with any extension-specific headers.
In the extension source directory run `phpize`, then
`./configure --with-php-config=/opt/opsolving/php/bin/php-config` and `make`.
Copy the resulting module and install its runtime dependencies in the final
stage. Enable it with an ini file under `/opt/opsolving/php/etc/conf.d/`.
Keep the runtime user at 1000:1000. The [CI extension check](tests/extension.sh)
compiles, installs and loads a small module in a disposable container.

## GitHub Actions

Base updates trigger automatic refreshes. Push a [new Git release tag](../README.md#releases) to select the full
matrix or a single directory. The workflow builds up to 20 combinations
of PHP series and base in parallel on Linux AMD64. Selected CLI and FPM
variants share one builder. Both Docker Hub tag forms are published after
all selected variants in the job pass the smoke tests.

Each job exports intermediate layers to
`opsolving/php:buildcache-<series>-<base>`. These are BuildKit caches.

Set the Actions secret `DOCKER_HUB_TOKEN` with write access to
`opsolving/php`. Set `DOCKER_HUB_USERNAME` if the token owner differs from
`opsolving`. The [base images](https://github.com/opsolving/base-images)
are maintained separately.
