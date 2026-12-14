# Runtime images

- Keep runtime-specific files, tests, documentation and Docker build context
  under the runtime directory. PHP uses `php/<series>/<cli|fpm>/<base>/Dockerfile`.
  Other runtimes use `<runtime>/<series>/<base>/Dockerfile`.
- Build and run tests only in GitHub Actions on linux/amd64. Keep at most
  20 simultaneous jobs, with one job per runtime, series and base.
- Publish tag releases or reconcile a newly published Opsolving base digest.
  Ordinary branch pushes must not release images. See README.md for scopes.
- Keep the tested non-root runtime contract and install toolchains in /opt/opsolving.
