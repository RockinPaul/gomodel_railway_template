# GoModel on Railway: the official image, run as root so it can write the
# root-owned Railway volume mounted at /app/data. The image is distroless
# (no shell), so there is no entrypoint to chown the mount and drop privileges.
FROM enterpilot/gomodel:0.2.15

USER 0:0

# SQLite database and captured media live here; Railway mounts the volume on it.
ENV SQLITE_PATH=/app/data/gomodel.db \
    MEDIA_STORAGE_PATH=/app/data/media \
    PID_FILE=/tmp/gomodel.pid
