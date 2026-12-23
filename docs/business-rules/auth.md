# Reglas de negocio: Autenticación
Servicio: `auth-service`. Historias: [E1](../user-stories/E1-autenticacion.md)

| ID | Regla |
|---|---|
| RN-AUTH-01 | El email es único. Se normaliza a minúsculas y sin espacios antes de comparar y guardar. |
| RN-AUTH-02 | La contraseña tiene entre 8 y 72 caracteres y, además, como máximo **72 bytes en UTF-8** (límite de BCrypt, que ignora lo que excede): 36 «ñ» (2 bytes cada una) pasan y 37 no. Se guarda con BCrypt. Nunca se registra en logs ni se devuelve. |
| RN-AUTH-03 | Todo registro público crea rol `USER`. `ADMIN` solo se asigna por seed inicial o por otro `ADMIN`. El seed lee `ADMIN_EMAIL` y `ADMIN_PASSWORD` al arrancar: si ambas están definidas y no existe un usuario con ese email, lo crea con rol `ADMIN` (la contraseña cumple RN-AUTH-02 y se guarda con BCrypt). Es idempotente: si el email ya existe no lo toca (no promueve ni cambia la contraseña de una cuenta existente). Si solo una de las dos variables está definida, o sus valores son inválidos, el servicio no arranca. La contraseña no se registra en logs. |
| RN-AUTH-04 | Login fallido devuelve el mismo mensaje y código 401 si el email no existe o la contraseña es incorrecta (evita enumerar usuarios). |
| RN-AUTH-05 | Tras 5 intentos fallidos consecutivos la cuenta se bloquea 15 minutos (423). Un login correcto reinicia el contador. |
| RN-AUTH-06 | Access token: 15 minutos. Refresh token: 7 días. |
| RN-AUTH-07 | El refresh token es de un solo uso: cada renovación emite uno nuevo e invalida el anterior (rotación). |
| RN-AUTH-08 | Si se presenta un refresh token ya usado o revocado, se revoca toda su familia (sospecha de robo), y la respuesta es el mismo 401 que para un token inexistente o vencido, sin revelar el motivo. El logout revoca el refresh token enviado junto con su familia (es la misma sesión), es idempotente (204 también si el token no se envía, no existe, venció o ya estaba revocado) y borra la cookie `refresh_token`. El token viaja en esa cookie `HttpOnly` o, si no hay cookie, en el cuerpo `{"refreshToken": "…"}`; si llegan ambos manda la cookie (ADR-0008). Se guardan solo hashes de refresh tokens. |
| RN-AUTH-09 | El access token es un JWT firmado con RS256 que contiene `sub` (userId), `email` y `role`. Solo `auth-service` tiene la clave privada; el gateway valida con la pública. |
| RN-AUTH-10 | Los servicios internos confían en las cabeceras `X-User-Id` y `X-User-Role` que pone el gateway. El gateway elimina esas cabeceras si vienen del cliente. Los servicios internos no se publican fuera de la red de Docker. |
