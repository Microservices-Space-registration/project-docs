#!/bin/sh
# Genera el par de claves RSA de desarrollo en ./secrets (ignorado por git).
# auth-service firma con la privada; api-gateway solo recibe la pública (RN-AUTH-09).
set -e

mkdir -p secrets
# Si se hizo `docker compose up` sin claves, Docker Desktop crea una carpeta con ese nombre.
[ -d secrets/jwt_public.pem ] && rmdir secrets/jwt_public.pem
if [ -f secrets/jwt_private.pem ] && [ -f secrets/jwt_public.pem ]; then
  echo "Ya existen claves en secrets/. Bórrelas si quiere regenerarlas."
  exit 0
fi

openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out secrets/jwt_private.pem
openssl rsa -in secrets/jwt_private.pem -pubout -out secrets/jwt_public.pem
# 644 y no 600: el contenedor corre como usuario no root y en Linux el bind mount conserva el dueño del host.
# Son claves solo de desarrollo; en producción el secreto viene del orquestador.
chmod 644 secrets/jwt_private.pem
echo "Claves creadas en secrets/"
