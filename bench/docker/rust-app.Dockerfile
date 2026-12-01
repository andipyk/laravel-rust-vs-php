# Build context: rust/   →  docker build -t lrlab-rust-app -f bench/docker/rust-app.Dockerfile rust
FROM rust:1.100 AS build
WORKDIR /src
COPY . .
RUN cargo build --release

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY . /app
COPY --from=build /src/target/release/laravel-rust-lab /app/app
ENV APP_ENV=production APP_DEBUG=false LOG_LEVEL=warn DATABASE_URL=postgres://postgres@lrlab-pg/laravel APP_URL=http://127.0.0.1:8100 SERVER_HOST=0.0.0.0
EXPOSE 8000
CMD ["/app/app"]
