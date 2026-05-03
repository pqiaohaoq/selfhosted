FROM python:3.13-alpine

ARG RADICALE_VERSION=3.7.2

RUN apk add --no-cache apache2-utils su-exec \
    && pip install --no-cache-dir "radicale[bcrypt]==${RADICALE_VERSION}"

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

RUN adduser -D -H radicale

EXPOSE 5232

VOLUME /data

ENTRYPOINT ["/entrypoint.sh"]
CMD ["radicale"]
