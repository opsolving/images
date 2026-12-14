# Opsolving images

[PHP](php/README.md) includes CLI and FPM images for PHP 8.2–8.6 on
Debian 12/13 and Alpine 3.24/3.25. Dockerfiles live under
`php/<series>/<variant>/<base>/`. Each runtime has its own build context.

- [PHP Dockerfiles and shared scripts](php/)
- [Published PHP tags](https://hub.docker.com/r/opsolving/php/tags)
- [Base image repository](https://github.com/opsolving/base-images)

## Releases

Only pushing a new Git tag starts a build. Branch pushes, pull requests,
scheduled events and manual dispatch do not build or publish images.

| Example Git tag | Images selected |
| --- | --- |
| `v1.0.0` | All 40 PHP images |
| `php/v1.0.0` | All 40 PHP images |
| `php/8.5/v1` | PHP 8.5, both variants and all four bases |
| `php/8.5/fpm/v1` | PHP 8.5 FPM on all four bases |
| `php/8.5/fpm/debian13/v1` | Only PHP 8.5 FPM on Debian 13 |

A tag without slashes selects all PHP images. For a scoped release, use
`php/` followed by the desired directory path and a unique release identifier.
The identifier selects a Git revision for the release. The Docker Hub tags
still use the PHP version, variant and base.

To publish a single image from the current commit, choose an unused tag:

```bash
git tag php/8.5/fpm/debian13/v1
git push origin refs/tags/php/8.5/fpm/debian13/v1
```
