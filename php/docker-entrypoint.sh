#!/bin/sh
set -e

echo "Limpiando cache de Symfony..."
php bin/console cache:clear --env=prod --no-debug

echo "Ejecutando migraciones de Doctrine..."
php bin/console doctrine:migrations:migrate --no-interaction --allow-no-migration

echo "Iniciando PHP-FPM..."
exec "$@"