# ADR-0006: Un repositorio por microservicio

- Estado: aceptada (reemplaza la parte de monorepo del ADR-0005)

## Contexto
El proyecto se aloja en la organización de GitHub `Microservices-Space-registration`. Se quiere que cada microservicio tenga su propio historial, CI e issues, como en un equipo real.

## Decisión
Siete repositorios:

| Repo | Contenido |
|---|---|
| `project-docs` | Visión, historias, reglas, arquitectura, ADRs, backlog, `docker-compose.yml`, scripts de BD y `.env.example` |
| `api-gateway` | Gateway |
| `auth-service` | Cuentas y tokens |
| `resource-service` | Catálogo |
| `booking-service` | Reservas |
| `notification-service` | Notificaciones |
| `frontend` | SPA React |

- Cada servicio tiene su propio `pom.xml` (o `package.json`), `Dockerfile`, CI y un `CLAUDE.md` corto que apunta a `project-docs`.
- Las imágenes se construyen en el CI de cada repo. El `docker-compose.yml` de `project-docs` las referencia por contexto de construcción (repos clonados como carpetas hermanas) o por imagen publicada.
- Flujo: una rama `feat/us-xxx-...` por historia, commits Conventional Commits y un PR por historia. El issue de la historia se enlaza con `Closes #n`.
- El backlog es un proyecto de GitHub a nivel de organización que agrupa los issues de todos los repos.

## Consecuencias
- (+) Historial, permisos y despliegue independientes por servicio.
- (−) Los cambios que cruzan servicios (un contrato de evento) necesitan varios PRs coordinados: contrato en `project-docs`, productor y luego consumidor.
- (−) Para trabajar con agentes hay que clonar varios repos juntos; el `CLAUDE.md` de cada uno explica la estructura de carpetas esperada.
