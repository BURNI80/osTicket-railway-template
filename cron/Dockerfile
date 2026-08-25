FROM alpine:3.20

RUN apk add --no-cache curl bash php83 php83-mysqli php83-curl php83-dom php83-mbstring php83-xml php83-phar php83-openssl php83-iconv php83-gd php83-zip

WORKDIR /app

COPY cron.sh /app/cron.sh
RUN chmod +x /app/cron.sh

CMD ["/app/cron.sh"]
