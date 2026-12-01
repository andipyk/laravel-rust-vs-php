# Laravel for Rust 0.1.2 vs Laravel 13 (PHP): same feature, measured

One small feature built twice, then load-tested under the same limits:

- `posts` table with 100,000 rows (title, category, body, published_at)
- Inertia + React page `/posts`, 25 per page, category filter
- JSON endpoint `/api/posts`
- feature tests for both

The React page (`Posts/Index.tsx`) is the same file in both apps.

| Folder | What |
|---|---|
| `rust/` | `laravel new --rust` (Laravel for Rust 0.1.2, laravel-cli 0.3.0) + the posts feature |
| `php/` | `laravel/react-starter-kit` dev-main (Laravel 13.45, Inertia 3, PHP 8.5) + Octane 2.26 + the same feature |
| `bench/` | benchmark scripts, Dockerfiles and the raw results |

## Results (2 Dec 2026)

Each app alone in Docker with `--cpus=2 --memory=1g`, same PostgreSQL 17 container,
`ab -k -c 50 -n 5000`, median of 3 runs, MacBook M1 8 GB. Requests per second:

| Endpoint | Rust 0.1.2 | Octane, 2 workers | FrankenPHP classic |
|---|---|---|---|
| `/up` (no database) | 36,183 | 3,417 | 1,019 |
| `/api/posts?page=2` | 1,056 | 190 | 137 |
| `/api/posts?page=2000` | 239 | 60 | 60 |
| `/posts?page=2` (Inertia) | 713 | 140 | 108 |
| Idle RAM | 17 MB | 130 MB | 64 MB |

Same endpoints with matched database concurrency (`bench/results-fair.txt`):

| Config | Parallel DB queries | `page=2` | `page=2000` | `/posts` |
|---|---|---|---|---|
| Rust, default pool | 10 | 1,056 | 239 | 713 |
| Octane, 8 workers | 8 | 265 | 112 | 163 |
| Rust, `DB_MAX_CONNECTIONS=2` | 2 | 387 | 83 | 322 |
| Octane, 2 workers | 2 | 190 | 60 | 140 |

Caveats:

- PHP's `/up` renders a Blade page and Rust's does not, so that row only shows empty-framework overhead.
  `ab` reports "failed" requests on PHP `/up` because its body length changes ("Response rendered in Xms"); none are non-2xx.
- PostgreSQL is not CPU-limited. CPU usage during the runs was not recorded.
- The page 2,000 query (`OFFSET 49975`) takes about 60 ms in Postgres by itself (EXPLAIN ANALYZE).
- One machine, one run set. Re-run before you quote these numbers.

## Run it yourself

Requirements: Docker, Node 22+, Rust 1.99+ (only for local Rust dev), ApacheBench (`ab`).

```bash
# shared database
docker network create lrlab
docker run -d --name lrlab-pg --network lrlab -p 5432:5432 \
  -e POSTGRES_HOST_AUTH_METHOD=trust -e POSTGRES_DB=laravel postgres:17-alpine
docker exec lrlab-pg psql -U postgres -c "create database php"

# Rust app: migrate + seed 100k posts (from rust/)
cd rust && cp .env.example .env && npm ci && npm run build
cargo run -- key:generate   # or set APP_KEY yourself
cargo run -- migrate && cargo run -- db:seed posts && cargo test
cd ..

# PHP app (from php/), PHP runs in Docker
docker build -t lrlab-php -f bench/docker/php.Dockerfile bench/docker
cd php && cp .env.example .env   # then set DB_CONNECTION=pgsql, DB_HOST=lrlab-pg, DB_DATABASE=php, DB_USERNAME=postgres
docker run --rm -v $PWD:/app -w /app lrlab-php composer install
docker run --rm -v $PWD:/app -w /app lrlab-php php artisan key:generate
npm ci && npm run build      # Wayfinder's Vite plugin calls `php artisan`, so PHP must be on PATH here
docker run --rm --network lrlab -v $PWD:/app -w /app lrlab-php sh -c 'php artisan migrate --force && php artisan db:seed --class=PostSeeder --force && php artisan test'
cd ..

# images + benchmark (from the repo root)
docker build -t lrlab-rust-app   -f bench/docker/rust-app.Dockerfile rust
docker build -t lrlab-php-app    -f bench/docker/php-app.Dockerfile php
docker build -t lrlab-php-octane -f bench/docker/php-octane.Dockerfile php
bench/all.sh    # Rust, Octane (2 workers), classic, one at a time
bench/fair.sh   # Rust pool 2, Octane 8 workers
```

Run the benchmark with nothing else busy in Docker. A Rust build running in the same Docker VM ruined my first PHP run.

## Things that surprised me

- `Query<T>` in Laravel for Rust is lenient: `?category=php` with `one_of(...)` falls back to `None` (200, all posts), not 422 like `$request->validate()` in PHP.
- In production, `TrustHosts` is on by default and the server binds to loopback unless `SERVER_HOST=0.0.0.0`.
- The bundled agent skill points to a `docs` folder inside the crate, but crate 0.1.2 excludes `/docs` in its `Cargo.toml`.

MIT. Laravel and Laravel for Rust are trademarks of their owners; this repo is an independent test.
