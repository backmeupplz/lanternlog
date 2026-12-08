FROM rust:1-trixie@sha256:df62ac7989cb1de3fe91497ed50fdb5148534baafcb75bdabef0a5f7b965f7a2 AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src src
RUN cargo build --release --locked

FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
# Inter draws the share images, with Noto for the letters of translated posts it lacks (Arabic, Devanagari, Thai,
# Chinese, Japanese, Korean...). The binary carries its own TLS roots; ca-certificates is only there for anything else
# that wants the system store. The upgrade pulls in Debian security fixes the base image doesn't have yet (openssl,
# zstd...), so a later fix only needs a no-cache rebuild.
ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get dist-upgrade -y \
  && apt-get install -y --no-install-recommends ca-certificates fonts-inter fonts-noto-core fonts-noto-cjk \
  && rm -rf /var/lib/apt/lists/*
COPY --from=build /src/target/release/lanternlog /usr/local/bin/lanternlog
ENV LANTERNLOG_DATA=/data PORT=8080
VOLUME /data
EXPOSE 8080
CMD ["lanternlog"]
