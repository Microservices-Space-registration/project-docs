# CLAUDE.md: Sistema de reservas de espacios (microservicios)

Lee primero [docs/00-vision.md](docs/00-vision.md) y [docs/architecture.md](docs/architecture.md). Las fuentes de verdad son las **reglas de negocio** (`docs/business-rules/`) y las **historias** (`docs/user-stories/`). El código las implementa; no las reinventa.

## Estructura (un repositorio por pieza, ver ADR-0006)
Organización de GitHub: `Microservices-Space-registration`. Los repos se clonan como carpetas hermanas:
```
project-docs/   (este repo: visión, historias, reglas, ADRs, backlog, docker-compose.yml, .env.example)
api-gateway/    (Spring Cloud Gateway)
auth-service/  resource-service/  booking-service/  notification-service/   (Spring Boot 3.3, Java 17, Maven)
frontend/       (React + Vite)
```
PostgreSQL: auth, booking. MongoDB: resource, notification. RabbitMQ para eventos.
Cada historia `US-*` es un issue en el repo del servicio que la implementa; el backlog es el proyecto "Backlog Reservas" de la organización.

## Cómo trabajar (flujo obligatorio)
1. Elige **una historia** (`US-*`). Trabaja una sola por rama/PR.
2. Lee la historia y **todas** las reglas `RN-*` que cita. Si falta una regla o hay contradicción, **detente y pregunta**; propón el texto en `docs/business-rules/` antes de codificar. No inventes reglas en el código.
3. Escribe primero la prueba que cubre el criterio de aceptación (nómbrala con el id: `US_BKG_02_rechazaSolapamiento`), luego el código mínimo que la pasa.
4. Ejecuta las pruebas del servicio tocado y compila lo que dependa de él.
5. Si tomas una decisión de arquitectura, añade un ADR en `docs/adr/`. Si cambias el contrato de un evento o una API, actualiza el doc en el mismo cambio.

## Definición de hecho (DoD)
- Cada criterio de aceptación cubierto por pruebas JUnit 5 que pasan, con caso feliz, caso no feliz y bordes (límites, nulos y vacíos, formatos, concurrencia). Mockito para colaboradores y Testcontainers para base de datos y broker; detalle en `docs/testing-y-documentacion-api.md`. En historias de infraestructura los criterios se verifican en CI o a mano y se anota en el PR.
- `mvn verify` en verde con JaCoCo en 80 % de líneas y 70 % de ramas como mínimo. En lógica crítica (seguridad, precios, solapamientos, reembolsos), prueba de sensibilidad: romper la regla a propósito y comprobar que alguna prueba falla.
- Endpoints nuevos documentados con OpenAPI (springdoc): resumen y un `@ApiResponse` por cada código que prometen las reglas, con `/swagger-ui.html` disponible.
- Validación de entrada en los límites (Bean Validation) y errores como `application/problem+json`.
- Sin secretos, contraseñas ni tokens en código, logs, ni el repositorio.
- Autorización comprobada en el servicio (rol y propiedad del recurso), no solo en el gateway.
- Documentación afectada actualizada.

## Convenciones de código
- Capas: `controller` (HTTP, DTOs) → `service` (reglas de negocio) → `repository`. Los controladores no contienen reglas.
- DTOs como `record`; las entidades nunca salen por la API.
- Las reglas puras (precio, transiciones) viven en clases sin dependencias de Spring, fáciles de probar.
- Inyección por constructor. Sin `@Autowired` en campos, sin Lombok salvo acuerdo.
- Fechas: `Instant` en UTC internamente; la zona horaria del espacio solo para horarios y recargos.
- Dinero: enteros en COP (`long`) o `BigDecimal`; nunca `double`.
- Paquete base `com.proyecto.<servicio>`. Config por variables de entorno (12-factor).
- Commits: Conventional Commits (`feat`, `fix`, `docs`, `test`, `refactor`, `chore`, `ci`), un commit por funcionalidad, p. ej. `feat(booking): rechaza solapamientos`. El id de la historia va en el cuerpo (`Refs US-BKG-02`).
- Git: una rama `feat/us-bkg-02-reservar` por historia desde `main`, un PR por historia con `Closes #n` en la descripción. Nunca commits directos a `main`.
- Los commits usan el correo `noreply` de GitHub del autor, nunca un correo personal (los repos son públicos).

## Comandos
```
mvn test                                # pruebas, dentro del repo de un servicio
mvn verify                              # incluye integración (requiere Docker)
docker compose up --build               # todo el sistema, desde project-docs (repos hermanos clonados)
npm ci && npm run dev                   # frontend en desarrollo (proxy /api -> :8080)
```

## Límites (pide confirmación antes de)
- Borrar o reescribir archivos de `docs/`, migraciones ya aplicadas o datos de volúmenes Docker.
- Añadir dependencias nuevas a un `pom.xml` o `package.json`.
- Cambiar contratos públicos: rutas, payloads de eventos, claims del JWT.
- Hacer `git push`, abrir PRs o tocar configuración fuera del repositorio.

## Higiene de contexto para agentes
- No pegues archivos enteros si basta una referencia `ruta:línea`. Lee solo el servicio de la historia actual.
- Mantén las tareas pequeñas y verificables; al terminar una historia, resume qué cambió, qué probaste y qué quedó pendiente.
- Si una tarea exige tocar más de un servicio, divídela: contrato primero (doc), luego productor, luego consumidor.
