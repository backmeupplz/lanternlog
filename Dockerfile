FROM rust:1-trixie@sha256:81a87d0b3d296888fc77f27fa8cd09a17b211a77f029254cbd6e67d148ec4539 AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src src
RUN cargo build --release --locked

FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
# Inter draws the share images, with Noto for the letters of translated posts it lacks (Arabic, Devanagari, Thai,
# Chinese, Japanese, Korean...); certificates let IndexNow pings leave over HTTPS. libzstd1: the base image's is older
# than Debian's fix for CVE-2026-124851.
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates fonts-inter fonts-noto-core fonts-noto-cjk libzstd1 \
  && rm -rf /var/lib/apt/lists/*
COPY --from=build /src/target/release/lanternlog /usr/local/bin/lanternlog
ENV LANTERNLOG_DATA=/data PORT=8080
VOLUME /data
EXPOSE 8080
CMD ["lanternlog"]
