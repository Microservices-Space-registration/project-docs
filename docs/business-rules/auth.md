# Reglas de negocio: Autenticación
Servicio: `auth-service`. Historias: [E1](../user-stories/E1-autenticacion.md)

| ID | Regla |
|---|---|
| RN-AUTH-01 | El email es único. Se normaliza a minúsculas y sin espacios antes de comparar y guardar. |
| RN-AUTH-02 | La contraseña tiene entre 8 y 72 caracteres (límite de BCrypt) y se guarda con BCrypt. Nunca se registra en logs ni se devuelve. |
| RN-AUTH-03 | Todo registro público crea rol `USER`. `ADMIN` solo se asigna por seed inicial o por otro `ADMIN`. |
| RN-AUTH-04 | Login fallido devuelve el mismo mensaje y código 401 si el email no existe o la contraseña es incorrecta (evita enumerar usuarios). |
| RN-AUTH-05 | Tras 5 intentos fallidos consecutivos la cuenta se bloquea 15 minutos (423). Un login correcto reinicia el contador. |
| RN-AUTH-06 | Access token: 15 minutos. Refresh token: 7 días. |
| RN-AUTH-07 | El refresh token es de un solo uso: cada renovación emite uno nuevo e invalida el anterior (rotación). |
| RN-AUTH-08 | Si se presenta un refresh token ya usado o revocado, se revoca toda su familia (sospecha de robo). El logout revoca el refresh token enviado. Se guardan solo hashes de refresh tokens. |
| RN-AUTH-09 | El access token es un JWT firmado con RS256 que contiene `sub` (userId), `email` y `role`. Solo `auth-service` tiene la clave privada; el gateway valida con la pública. |
| RN-AUTH-10 | Los servicios internos confían en las cabeceras `X-User-Id` y `X-User-Role` que pone el gateway. El gateway elimina esas cabeceras si vienen del cliente. Los servicios internos no se publican fuera de la red de Docker. |
