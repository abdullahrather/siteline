# The development image: PHP 8.5 with the extensions Laravel and PostgreSQL need, Composer, and
# the PostgreSQL 18 client for backups.
# The server code is mounted in, not copied.
FROM php:8.5-cli-bookworm

COPY --from=mlocati/php-extension-installer:2 /usr/bin/install-php-extensions /usr/local/bin/
RUN install-php-extensions pdo_pgsql intl zip bcmath pcntl opcache gd \
    && apt-get update && apt-get install -y --no-install-recommends git unzip postgresql-common \
    && /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y \
    && apt-get install -y --no-install-recommends postgresql-client-18 \
    && rm -rf /var/lib/apt/lists/*

# Job photos (up to 10 MB) and dictations (up to 25 MB) are bigger than PHP's 2 MB default.
RUN printf 'upload_max_filesize = 30M\npost_max_size = 32M\n' > /usr/local/etc/php/conf.d/uploads.ini

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Files the server writes belong to the host user, not root.
ARG UID=1000
ARG GID=1000
RUN groupadd -g ${GID} app && useradd -m -u ${UID} -g app app
USER app

WORKDIR /app
