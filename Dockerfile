# syntax=docker/dockerfile:1

# --- Build the server with a fixed version of Blood ---
FROM debian:trixie-slim AS build
ARG BLOOD_VERSION=0.0.25
ARG TARGETARCH
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates clang curl git lld libc6-dev \
    && rm -rf /var/lib/apt/lists/*
RUN set -eu; \
    case "$TARGETARCH" in \
        amd64) host=linux-x86_64 ;; \
        arm64) host=linux-arm64 ;; \
        *) echo "Blood has no release for $TARGETARCH" >&2; exit 1 ;; \
    esac; \
    archive="blood-$BLOOD_VERSION-$host.tar.gz"; \
    base="https://github.com/anomalyco/blood/releases/download/v$BLOOD_VERSION"; \
    cd /tmp; \
    curl -fsSLO "$base/$archive"; \
    curl -fsSLO "$base/SHA256SUMS.txt"; \
    grep "  $archive\$" SHA256SUMS.txt | sha256sum -c -; \
    mkdir /opt/blood; \
    tar -xzf "$archive" -C /opt/blood; \
    rm "$archive" SHA256SUMS.txt
ENV PATH="/opt/blood:$PATH"

WORKDIR /src
COPY . .
RUN blood pkg fetch \
    && blood build app.main -o /out/server \
    && blood build app.tools.migrate.main -o /out/migrate

# --- Run it ---
FROM debian:trixie-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /srv
COPY --from=build /out/server /out/migrate ./
COPY src/i18n ./src/i18n
USER nobody
# Inside a container, only listening on every address makes the port reachable.
ENV PUBLIC=true
EXPOSE 3000
CMD ["./server"]
