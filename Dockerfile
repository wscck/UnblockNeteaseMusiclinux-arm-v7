FROM node:22-bookworm-slim
# Keep ARMv7 support: node:lts-alpine no longer publishes a linux/arm/v7 manifest.

RUN set -ex \
    && mkdir /app \
    && apt-get update \
    && apt-get install -y --no-install-recommends python3 youtube-dl wget ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && wget https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -O /usr/local/bin/yt-dlp \
    && chmod a+rx /usr/local/bin/yt-dlp \
    && printf '%s\n' '--cache-dir /var/cache/yt-dlp' '--js-runtimes node:/usr/local/bin/node' > /etc/yt-dlp.conf

COPY ./precompiled/* /app/
COPY ./*.crt /app/
COPY ./*.key /app/

ENV SIGN_CERT /app/server.crt
ENV SIGN_KEY /app/server.key
ENV NODE_ENV production

WORKDIR /app

EXPOSE 8080 8081

ENTRYPOINT ["node", "app.js"]
