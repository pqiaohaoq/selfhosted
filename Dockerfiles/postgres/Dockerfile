FROM tensorchord/vchord-scratch:pg17-v1.1.1 AS vchord_scratch

FROM tensorchord/pgvecto-rs:pg17-v0.4.0 AS pgvecto_rs

FROM postgres:17.9

RUN apt-get update && \
    apt-get install -y --no-install-recommends postgresql-17-pgvector && \
    rm -rf /var/lib/apt/lists/*

COPY --from=vchord_scratch / /

COPY --from=pgvecto_rs \
    /usr/lib/postgresql/17/lib/vectors.so \
    /usr/lib/postgresql/17/lib/
COPY --from=pgvecto_rs \
    /usr/share/postgresql/17/extension/ \
    /usr/share/postgresql/17/extension/

CMD ["postgres", "-c", "shared_preload_libraries=vchord.so,vectors.so"]
