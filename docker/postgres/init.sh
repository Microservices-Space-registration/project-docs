#!/bin/sh
# Se ejecuta solo la primera vez que se crea el volumen de PostgreSQL.
# Una base y un usuario por servicio; ningún usuario puede conectarse a la base del otro.
set -e

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres <<EOSQL
CREATE ROLE auth LOGIN PASSWORD '$AUTH_DB_PASSWORD';
CREATE DATABASE authdb OWNER auth;
REVOKE CONNECT ON DATABASE authdb FROM PUBLIC;

CREATE ROLE booking LOGIN PASSWORD '$BOOKING_DB_PASSWORD';
CREATE DATABASE bookingdb OWNER booking;
REVOKE CONNECT ON DATABASE bookingdb FROM PUBLIC;
EOSQL

# btree_gist habilita la restricción de exclusión que evita solapamientos (ADR-0004); requiere superusuario.
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname bookingdb \
  -c "CREATE EXTENSION IF NOT EXISTS btree_gist;"
