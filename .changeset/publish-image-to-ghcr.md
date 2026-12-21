---
"mock-for-e2e": minor
---

Publish the Docker image to GHCR on every release, as `ghcr.io/fingerprintjs/mock-warden:vX.Y.Z` and `latest`, for `linux/amd64` and `linux/arm64`, with a build provenance attestation. The image now runs as the unprivileged `node` user with `NODE_ENV=production` and without dev dependencies.
