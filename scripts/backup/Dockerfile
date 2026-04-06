FROM alpine:latest
RUN apk add --no-cache postgresql16-client curl bash tzdata
RUN wget https://dl.min.io/client/mc/release/linux-amd64/mc -O /usr/local/bin/mc && chmod +x /usr/local/bin/mc
WORKDIR /app
COPY entrypoint.sh /app/entrypoint.sh
COPY backup.sh /app/backup.sh
RUN chmod +x /app/entrypoint.sh /app/backup.sh
ENTRYPOINT [ "/app/entrypoint.sh" ]
