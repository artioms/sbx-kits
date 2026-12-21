# syntax=docker/dockerfile:1

# Final mixin filesystem
FROM scratch

COPY --chmod=0755 local-models /usr/local/bin/local-models
