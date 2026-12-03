# syntax=docker/dockerfile:1
FROM docker.io/sbx/shell-docker-image:latest AS build

ARG VERSION=2.1.335

USER root

# Install Claude Code into an isolated staging directory.
# Install scripts stay enabled: the postinstall step places the
# platform-specific native executable behind bin/claude.
RUN npm install -g \
    --prefix /out/usr/local \
    "@anthropic-ai/claude-code@${VERSION}"

# Final mixin filesystem
FROM scratch

COPY --from=build /out/usr/local/ /usr/local/
