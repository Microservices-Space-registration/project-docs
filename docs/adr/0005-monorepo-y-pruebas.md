# ADR-0005: Monorepo, Docker Compose y estrategia de pruebas

- Estado: parcialmente reemplazada por [ADR-0006](0006-repositorio-por-servicio.md). Siguen vigentes las decisiones de tecnologías y de pruebas; el monorepo ya no.

## Decisión
- Un solo repositorio con una carpeta por servicio y `docker-compose.yml` en la raíz. Cada servicio tiene su propio `pom.xml` (sin POM padre compartido) para poder construirse y desplegarse de forma independiente.
- Java 17, Spring Boot 3.3.x, Spring Cloud 2023.0.x, React con Vite.
- Pruebas: unitarias para reglas puras (precio, transiciones de estado); integración con Testcontainers para repositorios, restricción de solapamiento y mensajería; un flujo end-to-end simple contra `docker compose`.
- CI (GitHub Actions) ejecuta compilación y pruebas de cada servicio y construye las imágenes.

## Consecuencias
- (+) Un solo `clone`, cambios coordinados en una misma PR, simple para trabajar con agentes (contexto completo).
- (−) Sin versionado independiente por servicio. Si el proyecto creciera se podría dividir en repositorios.
