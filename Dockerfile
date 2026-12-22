# syntax=docker/dockerfile:1
# LocalStash V2 runtime image, built from the ready-made program next to this file.
# No source code, Node or Go is needed on the server: Docker only copies the right binary
# (amd64 = Intel/AMD, arm64 = ARM such as a Raspberry Pi) into a minimal base image.
#
# distroless "static": CA certificates and time zones, no shell, no package manager.
FROM gcr.io/distroless/static-debian12:nonroot

# Set by Docker to this server's CPU type (amd64 or arm64).
ARG TARGETARCH
# --chmod makes it executable even if the file lost its permissions when copied over SMB.
COPY --chmod=0755 localstash-linux-${TARGETARCH} /localstash

ENV DATA_DIR=/data \
    LISTEN_ADDR=:8080
EXPOSE 8080
USER 65532:65532

# There is no shell or curl in this image, so the program checks itself (GET /api/health).
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD ["/localstash", "healthcheck"]

ENTRYPOINT ["/localstash"]
