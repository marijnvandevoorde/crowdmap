FROM php:8.6.1-fpm

# mbstring is no longer bundled since PHP 8.6 (symfony/polyfill-mbstring hides that from composer);
# the loop fails the build if an extension is missing.
RUN apt-get update && apt-get install -y \
    libsqlite3-dev \
    libonig-dev \
    unzip \
    && docker-php-ext-install pdo pdo_mysql pdo_sqlite mbstring \
    && rm -rf /var/lib/apt/lists/* \
    && for ext in pdo_mysql pdo_sqlite mbstring; do php -m | grep -qx "$ext" || { echo "missing PHP extension $ext"; exit 1; }; done

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

WORKDIR /app

COPY composer.json composer.lock* ./
RUN composer install --no-dev --optimize-autoloader

# Code is baked in; the only state is the database (MySQL in production).
COPY . .
# php-fpm runs as www-data; checkouts with private file modes would leave it unable to read the code
RUN chmod -R a+rX /app

# Create entrypoint script that runs migrations then starts php-fpm
RUN echo '#!/bin/sh\nphp bin/migrate up\nexec php-fpm' > /entrypoint.sh && chmod +x /entrypoint.sh

EXPOSE 9000

CMD ["/entrypoint.sh"]
