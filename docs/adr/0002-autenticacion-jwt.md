# ADR-0002: Autenticación con JWT RS256 validado en el gateway

- Estado: aceptada

## Contexto
Hay varios servicios y un solo punto de entrada. Compartir un secreto simétrico (HS256) con el gateway obliga a que cualquiera que lo conozca pueda fabricar tokens.

## Decisión
- `auth-service` firma con clave privada RSA; el gateway solo conoce la pública.
- Access token de 15 minutos; refresh token opaco de 7 días con rotación y detección de reutilización (RN-AUTH-06 a 08). Solo se guarda su hash.
- El gateway valida el token, descarta cualquier `X-User-*` del cliente y añade `X-User-Id` y `X-User-Role`. Los servicios internos confían en esas cabeceras y no son accesibles desde fuera de la red de Docker.
- La autorización fina (por ejemplo, "solo ADMIN") se aplica en cada servicio leyendo `X-User-Role`, para no depender solo del gateway.
- Las claves se generan con un script a `./secrets` (en `.gitignore`) y se montan como archivos.

## Consecuencias
- (+) Robar un servicio que verifica no permite emitir tokens.
- (+) Revocación efectiva vía refresh tokens, con ventana máxima de 15 minutos para el access token.
- (−) Más piezas que HS256: gestión de claves y rotación manual en v1.
- (−) En el navegador, el refresh token debería ir en cookie `HttpOnly; Secure; SameSite=Strict`, no en `localStorage`. El frontend v1 sigue esa opción.
