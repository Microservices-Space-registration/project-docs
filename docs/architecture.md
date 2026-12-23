# Arquitectura

## Vista general
```mermaid
flowchart LR
  FE[React SPA<br/>nginx] -->|/api| GW[api-gateway<br/>Spring Cloud Gateway]
  GW --> AUTH[auth-service]
  GW --> RES[resource-service]
  GW --> BKG[booking-service]
  GW --> NOT[notification-service]
  AUTH --- PG1[(PostgreSQL<br/>authdb)]
  BKG --- PG2[(PostgreSQL<br/>bookingdb)]
  RES --- M1[(MongoDB<br/>resourcedb)]
  NOT --- M2[(MongoDB<br/>notificationdb)]
  BKG -->|REST + Circuit Breaker| RES
  RES -->|REST: reservas futuras| BKG
  BKG -->|eventos| MQ{{RabbitMQ}}
  MQ --> NOT
```

## Servicios
| Servicio | Responsabilidad | Datos | Puerto |
|---|---|---|---|
| `api-gateway` | Punto único de entrada, valida JWT, enruta, pone `X-User-*`, responde 503/504 si un servicio no contesta y sirve el Swagger UI unificado | no tiene | 8080 |
| `auth-service` | Cuentas, login, refresh tokens, roles | PostgreSQL `authdb` | 8081 |
| `resource-service` | Catálogo, horarios, búsqueda | MongoDB `resourcedb` | 8082 |
| `booking-service` | Reservas, precios, pagos simulados, outbox | PostgreSQL `bookingdb` | 8083 |
| `notification-service` | Consume eventos, guarda y "envía" notificaciones, recordatorios | MongoDB `notificationdb` | 8084 |
| `frontend` | SPA React (Vite) servida por nginx, que a su vez hace proxy de `/api` al gateway | no tiene | 3000 |

Solo `frontend` y `api-gateway` publican puertos al host. Bases de datos, broker y servicios internos quedan en la red privada de Docker.

## Por qué cada base de datos
| Servicio | Motor | Razón |
|---|---|---|
| auth, booking | PostgreSQL | Integridad transaccional, restricciones (unicidad, exclusión de solapamientos), consistencia fuerte. |
| resource | MongoDB | Atributos distintos por tipo de espacio (esquema flexible) y lecturas por documento. |
| notification | MongoDB | Registro de eventos de crecimiento continuo, sin relaciones, lectura por usuario. |

## Patrones de diseño
| Patrón | Dónde | Para qué |
|---|---|---|
| API Gateway | `api-gateway` | Entrada única, seguridad transversal. |
| Database per Service | todos | Autonomía y bajo acoplamiento. |
| Repository | todos | Aislar la persistencia del dominio (Spring Data). |
| DTO + Mapper | controladores | No exponer entidades ni acoplar la API al modelo. |
| State | `booking-service` | Ciclo de vida de la reserva (RN-BKG-13) sin `if` dispersos. |
| Strategy | `booking-service` | Reglas de precio intercambiables: base, hora pico, fin de semana, descuento (RN-PRC). |
| Event-driven / Pub-Sub (coreografía) | booking → notification | Desacoplar efectos secundarios. |
| Transactional Outbox | `booking-service` | Publicar eventos sin perderlos ni duplicar estado (ADR-0003). |
| Idempotent Consumer | `notification-service` | Tolerar mensajes duplicados (RN-NOT-02). |
| Circuit Breaker + Retry + Timeout | booking → resource | Resiliencia (Resilience4j). |
| Dead Letter Queue | RabbitMQ | Aislar mensajes que no se pueden procesar. |
| Filter chain | gateway | Autenticación y trazabilidad como filtros componibles. |

## Contratos de eventos
Exchange `booking.events` (tipo topic), routing key `booking.<estado>`.
```json
{
  "eventId": "uuid",
  "type": "BookingConfirmed | BookingCancelled | BookingExpired",
  "occurredAt": "2026-01-15T14:30:00Z",
  "bookingId": "uuid",
  "userId": "uuid",
  "userEmail": "ana@mail.com",
  "resourceName": "Sala Andes",
  "startsAt": "2026-01-16T15:00:00Z",
  "endsAt": "2026-01-16T17:00:00Z",
  "refundAmount": 50000
}
```
Los cambios al contrato son compatibles hacia atrás: se añaden campos, no se quitan ni se renombran.

## Convenciones transversales
- **API:** REST, JSON, rutas bajo `/api/<servicio>/...`, errores como `application/problem+json` (RFC 7807), fechas ISO-8601 en UTC, paginación `?page=&size=`.
- **Seguridad:** JWT RS256 (RN-AUTH-09), refresh con rotación, BCrypt, validación de entrada con Bean Validation, secretos solo por variables de entorno o archivos montados, nunca en el repositorio.
- **Observabilidad:** `/actuator/health` en cada servicio (lo usan los healthchecks del compose) y logs a la salida estándar. Logs JSON con `traceId`, métricas y trazas distribuidas quedan fuera de v1.
- **Documentación de las APIs:** cada servicio publica su OpenAPI (springdoc) y el gateway los reúne en un único Swagger UI, `http://localhost:8080/swagger-ui.html`, que se desactiva con `DOCS_ENABLED=false` (US-GW-02, ADR-0007).
- **Configuración:** 12-factor, todo por variables de entorno con valores por defecto solo para desarrollo.
- **Contenerización:** Dockerfile multi-etapa por servicio, usuario no root, `docker compose` con healthchecks y `depends_on: service_healthy`.
- **Pruebas:** unitarias para reglas de negocio (RN-*), integración con Testcontainers (PostgreSQL, MongoDB, RabbitMQ), pruebas de contrato de eventos, un flujo end-to-end en compose.

## Riesgos conocidos
- `booking-service` y `resource-service` se llaman entre sí (reserva → espacio, desactivar → reservas futuras). Es aceptable por ser ambas lecturas con timeout, pero es acoplamiento a vigilar. Alternativa futura: que `resource-service` mantenga una proyección local alimentada por eventos.
- Consistencia eventual: la notificación puede llegar segundos después de confirmar la reserva.
