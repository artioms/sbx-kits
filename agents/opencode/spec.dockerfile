# syntax=docker/dockerfile:1
FROM docker.io/sbx/shell-docker-image:latest AS build

ARG TARGETARCH
ARG VERSION=2.6.6

USER root

# OpenCode 2 ships as a standalone executable on GitHub releases, not on npm.
# Verify the archive against the release's SHA256SUMS before extracting it.
RUN set -eux; \
    case "$TARGETARCH" in \
      amd64) arch=x64 ;; \
      arm64) arch=arm64 ;; \
      *) echo "Unsupported architecture: $TARGETARCH"; exit 1 ;; \
    esac; \
    asset="opencode-linux-${arch}.tar.gz"; \
    base="https://github.com/anomalyco/opencode/releases/download/v${VERSION}"; \
    mkdir -p /tmp/opencode /out/usr/local/bin; \
    cd /tmp/opencode; \
    curl -fsSL -o "$asset" "$base/$asset"; \
    curl -fsSL -o SHA256SUMS "$base/SHA256SUMS"; \
    grep " ${asset}\$" SHA256SUMS | sha256sum -c -; \
    tar -xzf "$asset"; \
    install -m 0755 opencode /out/usr/local/bin/opencode

# Final mixin filesystem
FROM scratch

COPY --from=build /out/usr/local/ /usr/local/
