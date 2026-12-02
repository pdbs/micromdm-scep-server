# -----------------------------------------------------------------------------
# Build Stage
# -----------------------------------------------------------------------------
FROM debian:trixie-slim AS builder

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        golang \
        git \
        build-essential \
        make \
        ca-certificates && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /src

RUN git clone https://github.com/micromdm/scep.git
RUN cd scep && make

# -----------------------------------------------------------------------------
# Runtime Stage
# -----------------------------------------------------------------------------
FROM debian:trixie-slim

RUN useradd \
        --system \
        --uid 10001 \
        --create-home \
        --home-dir /depot \
        --shell /usr/sbin/nologin \
        micromdm

COPY --from=builder /src/scep/scepserver-linux-amd64 /usr/bin/
COPY --from=builder /src/scep/scepclient-linux-amd64 /usr/bin/
COPY start.sh /
RUN chmod 0755 /start.sh

USER 10001:10001

EXPOSE 8080

ENTRYPOINT ["/start.sh"]
