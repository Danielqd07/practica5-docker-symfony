
# ETAPA 1: BASE
FROM php:8.4-fpm-alpine AS base

WORKDIR /app

RUN apk add --no-cache icu-libs libzip \
    && apk add --no-cache --virtual .build-deps \
        $PHPIZE_DEPS icu-dev libzip-dev \
    && docker-php-ext-install intl pdo_mysql zip opcache \
    && apk del .build-deps

COPY php/conf.d/app.ini /usr/local/etc/php/conf.d/app.ini

# ETAPA 2: BUILD
FROM base AS build

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

ENV APP_ENV=prod
ENV APP_DEBUG=0
ENV COMPOSER_ALLOW_SUPERUSER=1

COPY . .

RUN composer install --no-dev --no-interaction --optimize-autoloader --no-scripts \
    && php bin/console assets:install public \
    && php bin/console importmap:install \
    && php bin/console asset-map:compile

# ETAPA 3: APP
FROM base AS app

ENV APP_ENV=prod
ENV APP_DEBUG=0

COPY --from=build --chown=www-data:www-data /app /app

COPY php/docker-entrypoint.sh /usr/local/bin/app-entrypoint

RUN sed -i 's/\r$//' /usr/local/bin/app-entrypoint \
    && chmod +x /usr/local/bin/app-entrypoint \
    && mkdir -p var/cache var/log public/uploads \
    && chown -R www-data:www-data var public/uploads

USER www-data

ENTRYPOINT ["/usr/local/bin/app-entrypoint"]

CMD ["php-fpm"]

# ETAPA 4: PROXY
FROM nginx:alpine AS proxy

RUN apk add --no-cache openssl

WORKDIR /app

COPY --from=build /app/public /app/public

COPY nginx/nginx.conf /etc/nginx/conf.d/default.conf

COPY nginx/docker-entrypoint.sh /usr/local/bin/proxy-entrypoint

RUN sed -i 's/\r$//' /usr/local/bin/proxy-entrypoint \
    && chmod +x /usr/local/bin/proxy-entrypoint

ENTRYPOINT ["/usr/local/bin/proxy-entrypoint"]

CMD ["nginx", "-g", "daemon off;"]
