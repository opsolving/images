# Runtime images

- Keep runtime-specific files, tests, documentation and Docker build context
  under the runtime directory. PHP uses `php/<series>/<cli|fpm>/<base>/Dockerfile`.
- Keep PHP builds on Linux AMD64 in GitHub Actions. Run builds and smoke
  tests there only. Keep the 20-job matrix and shared cache per series and base.
- Publish only on a newly pushed release tag. Keep the Git tag selector and
  Docker Hub image names separate. See README.md for release scopes.
