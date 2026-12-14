# Opsolving images

These Linux AMD64 images run as `opsolving` (1000:1000) in
`/opt/opsolving/app`. Each runtime has its own Docker build context.

| Runtime | Series | Images | Example |
| --- | --- | ---: | --- |
| [PHP](php/README.md) | 8.2, 8.3, 8.4, 8.5, 8.6 | 40 | `opsolving/php:8.5-fpm-debian13` |
| [Python](python/README.md) | 3.11, 3.12, 3.13, 3.14, 3.15 | 20 | `opsolving/python:3.14-alpine3.25` |
| [Node.js](node/README.md) | 22, 24, 26 | 12 | `opsolving/node:24-debian13` |
| [Go](golang/README.md) | 1.26, 1.27 | 8 | `opsolving/golang:1.27-alpine3.24` |

The four suffixes are `debian12`, `debian13`, `alpine3.24` and `alpine3.25`.
Each image has both a series tag and an exact version tag. Both move when
the OS is refreshed. Use a digest for immutable deployments.

## Releases

A new Git tag selects the full matrix or a directory. Ordinary branch pushes
and pull requests do not start a build. The last component of a scoped Git tag
is a release identifier. It is not part of the Docker Hub tag.

| Example Git tag | Selected images |
| --- | --- |
| `v1.0.0` | All 80 images |
| `php/v1` | All 40 PHP images |
| `php/8.5/v1` | All 8 PHP 8.5 images |
| `php/8.5/fpm/v1` | PHP 8.5 FPM on all four bases |
| `php/8.5/fpm/debian13/v1` | One PHP image |
| `python/3.14/v1` | All four Python 3.14 images |
| `node/24/alpine3.25/v1` | One Node.js image |
| `golang/v1` | All eight Go images |

Example release from a reviewed commit:

```bash
git tag node/24/alpine3.25/v1
git push origin refs/tags/node/24/alpine3.25/v1
```

## Base refresh

[base-images](https://github.com/opsolving/base-images) schedules package
upgrades at midnight in Europe/Warsaw. The [runtime workflow](.github/workflows/images.yml)
checks Docker Hub at minutes 07, 22, 37 and 52 every hour. GitHub may delay
scheduled runs. A manual run performs the same reconciliation on main.

[The planner](ci/plan.py) requires a published AMD64 and ARM64 parent, then
pins its AMD64 manifest digest for the entire job. A successful main job
records that digest, source commit and published tags in a small Actions
artifact. A later sync skips recorded combinations. Failed or missing jobs
are retried independently. Records expire after four days, so a prolonged
interruption can cause a full refresh. Tag releases always rebuild their scope.

There are 60 jobs with up to 20 running at once. Each PHP job builds both
variants on one runner. The [build script](ci/build.sh) tests the images,
pushes the tested images and compares the two published manifests per image.
PHP and Python use separate Docker Hub build caches for each series and base.
Tags beginning with `buildcache-` contain build data only.

Set `DOCKER_HUB_TOKEN` in Actions with write access to the four repositories.
Use `DOCKER_HUB_USERNAME` if the token owner differs from `opsolving`.
Cross-repository synchronization reads public Docker Hub metadata and does
not need a GitHub token with write access to another repository.
