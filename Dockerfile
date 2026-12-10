
FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    fortune-mod \
    fortunes-min \
    cowsay \
    netcat-openbsd \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /app \
    && chown 10001:10001 /app

ENV PATH="/usr/games:${PATH}"

WORKDIR /app

COPY --chown=10001:10001 wisecow.sh .

RUN chmod +x wisecow.sh

USER 10001:10001

EXPOSE 4499

CMD ["./wisecow.sh"]

