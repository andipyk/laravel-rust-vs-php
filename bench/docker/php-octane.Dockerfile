# Build context: php/ (after composer install + npm run build)
FROM lrlab-php
WORKDIR /app
COPY . /app
ENV APP_ENV=production APP_DEBUG=false LOG_LEVEL=warning
RUN php artisan optimize
EXPOSE 8000
CMD ["php", "artisan", "octane:frankenphp", "--host=0.0.0.0", "--port=8000", "--workers=2"]
