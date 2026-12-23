# ADR-0008: Refresh token en cookie HttpOnly

- Estado: aceptada (concreta la última consecuencia del [ADR-0002](0002-autenticacion-jwt.md))

## Contexto
US-FE-01 CA-4 exige que los tokens no se guarden en `localStorage`: «refresh en cookie HttpOnly, access en memoria». Hoy `register` y `login` solo devuelven el refresh token dentro del JSON, así que el navegador tendría que guardarlo por su cuenta: en `localStorage` (legible por cualquier script de la página) o en memoria (se pierde al recargar y obliga a iniciar sesión otra vez). Un XSS que lea un refresh token guardado en el navegador mantiene la sesión 7 días, incluso después de que el usuario cierre la pestaña.

Los clientes que no son navegadores (scripts, apps móviles, pruebas) y los criterios ya aprobados de US-AUTH-01 y 02 esperan el `refreshToken` en el JSON, así que ese cuerpo no se puede quitar sin romperlos.

## Decisión
- `register`, `login` y `refresh` añaden la cookie `refresh_token` con `HttpOnly; SameSite=Strict; Path=/api/auth; Max-Age=<TTL del refresh, 604800>`. `Secure` se controla con `COOKIE_SECURE` (por defecto `true`; el compose de desarrollo sobre http usa `false`) y el `Path` con `auth.cookie.path`. El cuerpo JSON **sigue incluyendo** `refreshToken` y no cambia.
- `POST /auth/refresh` y `POST /auth/logout` toman el token de la cookie `refresh_token` o, si no hay cookie (o está vacía), del cuerpo `{"refreshToken": "…"}`. **Si llegan ambos manda la cookie.**
- `POST /auth/logout` no exige access token (el refresh token es la credencial), revoca el token, borra la cookie (`Max-Age=0` con los mismos `Path`, `SameSite` y `Secure`) y responde 204 siempre, también si el token no existe, venció o ya estaba revocado. El gateway lo trata como ruta pública, igual que `register`, `login` y `refresh`.
- El frontend guarda el access token **solo en memoria**, no lee ni guarda el `refreshToken` del JSON y restaura la sesión llamando a `/api/auth/refresh` al arrancar.

## Consecuencias
- (+) El JavaScript de la página no puede leer la cookie: un XSS ya no se lleva el refresh token a otro dispositivo ni lo deja usable cuando se cierra la pestaña.
- (+) `Path=/api/auth` hace que el navegador solo la envíe a los endpoints de auth; ni catálogo ni reservas la reciben.
- (+) Compatibilidad: los clientes que no son navegadores siguen usando el cuerpo sin cambios.
- (−) **CSRF.** Una cookie viaja sola, así que la defensa es `SameSite=Strict` (el navegador no la envía en peticiones entre sitios) más `Path=/api/auth`. Como defensa adicional, si la petición trae cuerpo debe ser JSON (un formulario de otro sitio no puede enviar `application/json` sin pasar por CORS). No hay token anti-CSRF aparte. Un `refresh` forzado desde otro sitio no le da tokens al atacante: no puede leer la respuesta.
- (−) **XSS.** `HttpOnly` evita robar la cookie, pero no impide que un script ya ejecutándose en la página llame a `/api/auth/refresh` mientras la pestaña está abierta, ni que lea el `refreshToken` del JSON si intercepta `fetch`. Por eso el frontend ni lo lee ni lo guarda. Mejora futura: omitir `refreshToken` del cuerpo cuando el cliente lo pida con una cabecera propia de clientes web.
- (−) **Pestañas simultáneas.** Dos `refresh` con el mismo token a la vez se resuelven como reutilización: uno gana y el otro recibe 401 y revoca toda la familia (RN-AUTH-08), así que ambas pestañas pueden quedar desconectadas. Las pestañas comparten la cookie, de modo que solo ocurre si piden en el mismo instante; es el coste conocido de detectar reutilización.
- (−) `Secure` exige HTTPS fuera de desarrollo; en desarrollo sobre http hay que poner `COOKIE_SECURE=false`.
- (−) `Path=/api/auth` acopla el servicio al prefijo `/api` del gateway (por eso es configurable).

## Alternativas descartadas
- **`localStorage` o `sessionStorage`:** cualquier XSS lee el token. Lo prohíbe US-FE-01 CA-4.
- **Refresh token solo en memoria:** es seguro, pero se pierde al recargar y obliga a iniciar sesión en cada recarga.
- **BFF (backend for frontend) con sesión en el servidor:** los tokens nunca llegarían al navegador y es lo más robusto, pero añade un componente con estado compartido, desproporcionado para esta versión.
- **Token anti-CSRF (double submit):** `SameSite=Strict` ya cubre los navegadores actuales y el token sumaría estado y código en el frontend.
