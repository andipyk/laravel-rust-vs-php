# Build context: php/ (after composer install + npm run build)
FROM lrlab-php
WORKDIR /app
COPY . /app
ENV APP_ENV=production APP_DEBUG=false LOG_LEVEL=warning
RUN php artisan optimize
EXPOSE 8000
CMD ["frankenphp", "php-server", "--root", "public", "--listen", ":8000"]
