# Sistema de reservas de espacios

Microservicios con Java 17, Spring Boot, React, PostgreSQL, MongoDB, RabbitMQ, JWT y Docker.

- Visión y supuestos: [docs/00-vision.md](docs/00-vision.md)
- Historias de usuario: [docs/user-stories/](docs/user-stories/)
- Reglas de negocio: [docs/business-rules/](docs/business-rules/)
- Arquitectura y patrones: [docs/architecture.md](docs/architecture.md)
- Decisiones (ADRs): [docs/adr/](docs/adr/)
- Guía para agentes de IA: [CLAUDE.md](CLAUDE.md)

## Levantar el sistema
Clone los repos como carpetas hermanas (el compose construye `../api-gateway` y `../auth-service`).
```
cp .env.example .env          # cambie las contraseñas
sh scripts/generate-keys.sh   # par RSA de desarrollo en secrets/ (ignorado por git); ejecútelo antes de `up`
docker compose up -d --build  # bases, RabbitMQ y auth-service (sin puertos al host) + gateway en http://localhost:8080
docker compose down -v        # apaga y borra los datos
```
El gateway recibe solo la clave **pública**; la privada es para `auth-service`.
Cada contenedor lleva tope de memoria (`mem_limit`) y la JVM usa el 50 % del suyo como heap; así el stack completo ronda los 3 GB. En Windows, Docker Desktop (WSL2) por defecto puede quedarse con la mitad de la RAM: si va justo, limítelo en `%USERPROFILE%\.wslconfig` (`[wsl2]` `memory=6GB`) y ejecute `wsl --shutdown`.
Las bases se crean solo la primera vez que existe el volumen. Si cambia una contraseña en `.env` después, ejecute `docker compose down -v` para recrearlas.

## CI de los servicios
Los pipelines viven aquí como workflows reutilizables. Cada repo de servicio añade `.github/workflows/ci.yml`:
```yaml
name: ci
on:
  pull_request:
  push:
    branches: [main]
jobs:
  ci:
    uses: Microservices-Space-registration/project-docs/.github/workflows/java-ci.yml@main   # frontend: node-ci.yml
```
- **Servicios Java:** `mvn verify` (compila, pruebas unitarias y de integración) y `docker build`.
- **Frontend:** `npm ci`, `npm run build`, `npm test` y `docker build`.
- El check se llama `ci / build`. Se marca como obligatorio en la protección de `main` de cada repo, de modo que un PR con pruebas fallidas no se puede fusionar.
- `project-docs` tiene su propio check, `validar`.

## Plan de implementación (cortes verticales, en orden)
Detalle con prioridad y puntos en [docs/backlog.md](docs/backlog.md) (30 historias, 134 puntos).

| # | Corte | Historias | Entregable |
|---|---|---|---|
| 0 | Base | US-OPS-01, 02 | `docker-compose` con Postgres, Mongo, RabbitMQ; CI por repo |
| 1 | Cuentas | US-GW-01, US-AUTH-01, 02, US-FE-01 | Registro y login con JWT RS256, gateway valida |
| 2 | Catálogo | US-RES-01 a 05, US-FE-02, US-GW-02 | CRUD y búsqueda de espacios (MongoDB) |
| 3 | Reservas | US-BKG-08, 01, 02, 05 | Precio, disponibilidad y reserva sin solapamiento |
| 4 | Pago y ciclo de vida | US-BKG-03, 04, 06, US-FE-03 | Pago idempotente, cancelación, expiración |
| 5 | Eventos | US-BKG-09, US-NOT-01 | Outbox, RabbitMQ, consumidor idempotente, DLQ |
| 6 | Sesión robusta | US-AUTH-03, 04 | Refresh con rotación, logout |
| 7 | Extras | US-BKG-07, US-NOT-02, 03, US-AUTH-05, US-FE-04 | Administración y recordatorios |
