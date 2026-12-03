# syntax=docker/dockerfile:1
FROM docker.io/sbx/shell-docker-image:latest AS build

ARG VERSION=3.0.76

USER root

# Install Cline and its platform-specific executable
RUN npm install -g \
    --prefix /out/usr/local \
    "cline@${VERSION}"

# Final mixin filesystem
FROM scratch

COPY --from=build /out/usr/local/ /usr/local/
