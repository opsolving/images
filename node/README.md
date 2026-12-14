# Node.js

Use `opsolving/node:<series>-<base>` or the full Node.js release number.
Series 22, 24 and 26 currently pin 22.24.0, 24.24.0 and 26.15.0 respectively.
Each Dockerfile copies Node.js and npm from a digest-pinned official image
for the matching distribution into `/opt/opsolving/node`. The PATH includes
npm and npx. Global packages use the writable `/opt/opsolving/.local` prefix.

```dockerfile
FROM opsolving/node:24-debian13
COPY --chown=1000:1000 package*.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --chown=1000:1000 . .
CMD ["node", "server.js"]
```

For native add-ons, install Python, make and a C++ compiler in a separate
build stage using the same parent. Keep node_modules built for musl on Alpine
and those built for glibc on Debian. See the [installation check](tests/smoke.sh).
