FROM rust:1-trixie@sha256:d8efef4176c256ac3b3a94cb964ce570e37906df5a818b4e8a0993a886b5932f AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src src
RUN cargo build --release --locked

FROM debian:trixie-slim@sha256:353279db7fe205451ab3aaf24621c31ce51c344b72fc8a1e9e8003dc03833747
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
