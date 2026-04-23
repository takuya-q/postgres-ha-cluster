FROM alpine:latest
RUN apk add --no-cache postgresql16-client curl bash tzdata netcat-openbsd

RUN wget https://dl.min.io/client/mc/release/linux-amd64/mc -O /usr/local/bin/mc && chmod +x /usr/local/bin/mc

RUN curl -L https://github.com/golang-migrate/migrate/releases/download/v4.17.0/migrate.linux-amd64.tar.gz | tar xvz && \
    mv migrate /usr/local/bin/migrate && chmod +x /usr/local/bin/migrate
WORKDIR /app
COPY entrypoint.sh /app/entrypoint.sh
COPY backup.sh /app/backup.sh
RUN chmod +x /app/entrypoint.sh /app/backup.sh
ENTRYPOINT [ "/app/entrypoint.sh" ]