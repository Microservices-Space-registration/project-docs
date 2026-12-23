# Épica E5: Plataforma y frontend
Historias transversales: gateway, operación y pantallas. Reglas: [auth.md](../business-rules/auth.md) (RN-AUTH-09, RN-AUTH-10) y [architecture.md](../architecture.md)

---

## US-GW-01 · Entrada única con validación de token
**Prioridad:** Alta · **Puntos:** 5 · **Servicio:** api-gateway · **Reglas:** RN-AUTH-09, RN-AUTH-10

**Yo como** usuario autenticado **necesito poder** que todas mis peticiones pasen por un único punto que valide mi token **para** que los servicios internos estén protegidos, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Token válido
  Cuando llamo a una ruta protegida con un access token vigente
  Entonces el gateway reenvía la petición con X-User-Id, X-User-Role y X-User-Email

CA-2 Sin token, token inválido o expirado
  Entonces recibo 401 con application/problem+json

CA-3 Cabeceras falsificadas
  Cuando el cliente envía X-User-Role o X-User-Id
  Entonces el gateway las descarta y pone las del token

CA-4 Rutas públicas
  Entonces /api/auth/register, /api/auth/login, /api/auth/refresh y /api/auth/logout no exigen token

CA-5 Rutas
  Entonces /api/auth, /api/resources, /api/bookings y /api/notifications se enrutan a su servicio
  Y cualquier otra ruta responde 404 con application/problem+json

CA-6 Servicio no disponible
  Cuando el servicio destino no acepta la conexión o no responde a tiempo
  Entonces recibo 503 (sin conexión) o 504 (sin respuesta a tiempo) con application/problem+json
  Y el mensaje no revela nombres de host ni detalles internos
```

## US-GW-02 · Documentación unificada de las APIs
**Prioridad:** Media · **Puntos:** 5 · **Servicio:** api-gateway · **Reglas:** ADR-0007

**Yo como** desarrollador o integrador **necesito poder** consultar la documentación OpenAPI de todos los microservicios en un único Swagger UI **para** conocer los endpoints, sus códigos de respuesta y probarlos sin acceder a cada servicio, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Un solo Swagger UI
  Cuando abro /swagger-ui.html en el gateway
  Entonces puedo elegir entre la documentación de auth, resources, bookings y notifications

CA-2 Documentos enrutados
  Cuando pido /docs/{servicio}/v3/api-docs
  Entonces el gateway devuelve el OpenAPI de ese servicio sin exigir token

CA-3 Probar endpoints protegidos
  Entonces el UI permite autorizar con un token Bearer y las peticiones pasan por el gateway con /api

CA-4 Servicio caído
  Cuando un servicio no responde
  Entonces los demás documentos siguen disponibles y el caído muestra un error claro

CA-5 Producción
  Entonces el Swagger UI y los documentos se pueden desactivar con una propiedad de entorno
```

## US-OPS-01 · Levantar todo el sistema con un comando
**Prioridad:** Alta · **Puntos:** 3 · **Servicio:** project-docs (docker-compose) · **Reglas:** ver ADR-0001

**Yo como** desarrollador **necesito poder** levantar bases de datos, broker y servicios con `docker compose up` **para** trabajar y demostrar el sistema localmente, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Arranque
  Cuando ejecuto docker compose up
  Entonces PostgreSQL, MongoDB y RabbitMQ quedan healthy
  (cada microservicio, el gateway y el frontend se añaden al compose con su propia historia)

CA-2 Aislamiento
  Entonces las bases de datos y el broker no publican puertos al host

CA-3 Un usuario de base de datos por servicio
  Entonces cada servicio usa credenciales distintas con acceso solo a su base

CA-4 Secretos
  Entonces las contraseñas vienen de .env (con .env.example de plantilla) y el compose falla si falta alguna
```

## US-OPS-02 · Integración continua por repositorio
**Prioridad:** Alta · **Puntos:** 3 · **Servicio:** todos los repos · **Reglas:** ver ADR-0005

**Yo como** desarrollador **necesito poder** que cada pull request compile, pruebe y construya la imagen Docker **para** detectar errores antes de mergear, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Pull request
  Cuando abro un PR
  Entonces GitHub Actions compila, ejecuta las pruebas y construye la imagen

CA-2 Fallo bloquea
  Cuando una prueba falla
  Entonces el PR no puede mergearse
```

## US-FE-01 · Pantallas de cuenta
**Prioridad:** Alta · **Puntos:** 5 · **Servicio:** frontend · **Historias cubiertas:** US-AUTH-01 a 04

**Yo como** visitante o usuario **necesito poder** registrarme, iniciar y cerrar sesión desde la web **para** usar el sistema sin herramientas técnicas, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Formularios de registro y login con validación y mensajes de error claros
CA-2 La sesión se renueva sola al vencer el access token; si el refresh falla, se redirige al login
CA-3 Las rutas protegidas redirigen al login si no hay sesión
CA-4 Los tokens no se guardan en localStorage (refresh en cookie HttpOnly, access en memoria)
```

## US-FE-02 · Pantallas de catálogo
**Prioridad:** Alta · **Puntos:** 5 · **Servicio:** frontend · **Historias cubiertas:** US-RES-01 a 05

**Yo como** usuario o administrador **necesito poder** buscar, ver y (si soy ADMIN) gestionar espacios desde la web **para** elegir dónde reservar, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Listado con filtros de tipo, capacidad y atributos, paginado
CA-2 Detalle de espacio con horario y precio
CA-3 Formularios de crear, editar y desactivar visibles solo para ADMIN
```

## US-FE-03 · Pantallas de reserva y pago
**Prioridad:** Alta · **Puntos:** 8 · **Servicio:** frontend · **Historias cubiertas:** US-BKG-01 a 04, 08

**Yo como** usuario **necesito poder** elegir una franja libre, ver el precio, pagar y cancelar desde la web **para** completar una reserva, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Calendario de disponibilidad del día con franjas libres y ocupadas
CA-2 Resumen con precio y desglose antes de confirmar
CA-3 Cuenta regresiva de 10 minutos de la retención y botón de pago
CA-4 Cancelación con mensaje del reembolso que se recibirá
CA-5 Mensajes claros para 409 (ocupado) y 422 (regla incumplida)
```

## US-FE-04 · Mis reservas, notificaciones y administración
**Prioridad:** Media · **Puntos:** 3 · **Servicio:** frontend · **Historias cubiertas:** US-BKG-05, 07, US-NOT-03

**Yo como** usuario o administrador **necesito poder** ver mis reservas y notificaciones (y todas las reservas si soy ADMIN) **para** gestionarlas, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Lista de mis reservas con filtro por estado
CA-2 Lista de notificaciones, más recientes primero
CA-3 Vista de todas las reservas con filtros, solo para ADMIN
```
