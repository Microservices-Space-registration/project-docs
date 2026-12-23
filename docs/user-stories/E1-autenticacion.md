# Épica E1: Autenticación y cuentas
Servicio: `auth-service` · Reglas: [auth.md](../business-rules/auth.md)

Escala de puntos: Fibonacci (1, 2, 3, 5, 8). Prioridad: Alta = Must, Media = Should, Baja = Could.

---

## US-AUTH-01 · Registrarme
**Prioridad:** Alta · **Puntos:** 3 · **Servicio:** auth-service · **Reglas:** RN-AUTH-01, RN-AUTH-02, RN-AUTH-03

**Yo como** visitante **necesito poder** crear una cuenta con email y contraseña **para** reservar espacios, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Registro exitoso
  Dado que no existe una cuenta con "ana@mail.com"
  Cuando envío email "ana@mail.com" y contraseña "Segura123"
  Entonces recibo 201 con access token y refresh token
  Y mi rol es USER

CA-2 Email duplicado (sin distinguir mayúsculas)
  Dado que existe la cuenta "ana@mail.com"
  Cuando intento registrar "ANA@mail.com"
  Entonces recibo 409

CA-3 Contraseña inválida
  Cuando envío una contraseña de menos de 8 o más de 72 caracteres
  Entonces recibo 400 con el detalle del campo inválido

CA-4 La contraseña nunca se expone
  Entonces la contraseña se guarda con BCrypt y no aparece en respuestas ni en logs
```

## US-AUTH-02 · Iniciar sesión
**Prioridad:** Alta · **Puntos:** 5 · **Servicio:** auth-service · **Reglas:** RN-AUTH-04, RN-AUTH-05, RN-AUTH-06, RN-AUTH-09

**Yo como** usuario registrado **necesito poder** iniciar sesión con mis credenciales **para** acceder a mis reservas, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Login correcto
  Cuando envío credenciales válidas
  Entonces recibo 200 con access token JWT RS256 (15 min) y refresh token (7 días)

CA-2 Credenciales inválidas
  Cuando envío una contraseña incorrecta
  Entonces recibo 401 con el mismo mensaje que para un email inexistente

CA-3 Bloqueo por intentos fallidos
  Dado que fallé 5 veces seguidas el login
  Cuando intento de nuevo dentro de 15 minutos
  Entonces recibo 423 aunque la contraseña sea correcta

CA-4 Un login correcto reinicia el contador de fallos
```

## US-AUTH-03 · Renovar sesión
**Prioridad:** Alta · **Puntos:** 8 · **Servicio:** auth-service · **Reglas:** RN-AUTH-07, RN-AUTH-08

**Yo como** usuario autenticado **necesito poder** renovar mi access token sin volver a escribir mi contraseña **para** no ser desconectado cada 15 minutos, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Renovación con rotación
  Dado un refresh token vigente
  Cuando lo envío a /auth/refresh
  Entonces recibo un access token nuevo y un refresh token nuevo
  Y el refresh token anterior queda inválido

CA-2 Reutilización de un refresh token ya rotado
  Cuando envío un refresh token que ya fue usado
  Entonces recibo 401
  Y todos los refresh tokens de esa familia quedan revocados

CA-3 Refresh token vencido o inexistente
  Entonces recibo 401

CA-4 Solo se almacena el hash del refresh token
```

> **Dónde viaja el token ([ADR-0008](../adr/0008-refresh-token-en-cookie-httponly.md)):** el navegador lo envía en la cookie `HttpOnly` `refresh_token` (sin cuerpo); otros clientes lo envían en el cuerpo `{"refreshToken": "…"}`. Si llegan ambos, manda la cookie. Cada renovación (igual que `register` y `login`) responde además con la cookie nueva. Todos los 401 llevan el mismo mensaje: no se revela si el token no existía, venció, ya estaba usado o estaba revocado.

## US-AUTH-04 · Cerrar sesión
**Prioridad:** Media · **Puntos:** 2 · **Servicio:** auth-service · **Reglas:** RN-AUTH-08

**Yo como** usuario autenticado **necesito poder** cerrar sesión **para** que mi refresh token deje de ser válido, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Logout
  Cuando llamo a /auth/logout con mi refresh token
  Entonces recibo 204
  Y ese refresh token ya no sirve para renovar

CA-2 Logout repetido
  Cuando repito el logout con el mismo token
  Entonces recibo 204 (idempotente)
```

> **Dónde viaja el token ([ADR-0008](../adr/0008-refresh-token-en-cookie-httponly.md)):** igual que en US-AUTH-03: en la cookie `HttpOnly` `refresh_token` o, si no hay cookie, en el cuerpo `{"refreshToken": "…"}`; si llegan ambos, manda la cookie. El logout no exige access token (el refresh token es la credencial), borra la cookie (`Max-Age=0`) y responde 204 siempre: también si el token no se envía, no existe, venció o ya estaba revocado.

## US-AUTH-05 · Gestionar roles
**Prioridad:** Baja · **Puntos:** 3 · **Servicio:** auth-service · **Reglas:** RN-AUTH-03

**Yo como** administrador **necesito poder** promover a otro usuario a ADMIN **para** delegar la gestión, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Promoción exitosa
  Cuando un ADMIN llama a PUT /auth/users/{id}/role con ADMIN
  Entonces recibe 200 y el usuario tiene el nuevo rol en sus próximos tokens

CA-2 Un USER intenta cambiar roles
  Cuando un USER llama al mismo endpoint
  Entonces recibe 403

CA-3 Usuario inexistente
  Entonces recibe 404

CA-4 ADMIN inicial por seed
  Dado que ADMIN_EMAIL y ADMIN_PASSWORD están definidas
  Cuando auth-service arranca y no existe un usuario con ese email
  Entonces se crea con rol ADMIN
  Y si el email ya existe no se modifica, y si solo una de las dos variables está definida el servicio no arranca
```

> **Detalles:** el rol del que llama se lee de `X-User-Role` (RN-AUTH-10) y se comprueba en el servicio. Sin identidad (`X-User-Id` o `X-User-Role` ausentes o inválidas) → 401; un `{id}` que no es UUID o un rol distinto de `USER`/`ADMIN` → 400. El seed solo crea cuentas nuevas: nunca promueve ni cambia la contraseña de una que ya existe, y la contraseña no se registra en logs.
