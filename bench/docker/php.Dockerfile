FROM dunglas/frankenphp:php8.5
RUN install-php-extensions pdo_pgsql pcntl opcache intl zip bcmath
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
RUN echo "opcache.enable_cli=1\nmemory_limit=512M" > /usr/local/etc/php/conf.d/zz-lab.ini
