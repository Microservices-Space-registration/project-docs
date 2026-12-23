# Backlog del producto

Fuente de verdad: los archivos de [user-stories/](user-stories/). Este documento es el resumen y el orden de entrega. En GitHub, cada historia es un issue en el repositorio del servicio que la implementa, y todos se agrupan en el proyecto de la organización.

Puntos de historia: escala Fibonacci. 1 punto = una tarea trivial de medio día; 8 = el máximo permitido por historia (si pasa de 8 se divide). **30 historias, 134 puntos.**

## Resumen por épica
| Épica | Historias | Puntos |
|---|---|---|
| E1 Autenticación | 5 | 21 |
| E2 Espacios | 5 | 20 |
| E3 Reservas y pagos | 9 | 41 |
| E4 Notificaciones | 3 | 15 |
| E5 Plataforma y frontend | 8 | 37 |
| **Total** | **30** | **134** |

## Orden de entrega (cortes)
| Corte | Historia | Prioridad | Pts | Repo |
|---|---|---|---|---|
| 0 | US-OPS-01 Levantar todo con un comando | Alta | 3 | project-docs |
| 0 | US-OPS-02 Integración continua | Alta | 3 | todos |
| 1 | US-GW-01 Entrada única con validación de token | Alta | 5 | api-gateway |
| 1 | US-AUTH-01 Registrarme | Alta | 3 | auth-service |
| 1 | US-AUTH-02 Iniciar sesión | Alta | 5 | auth-service |
| 1 | US-FE-01 Pantallas de cuenta | Alta | 5 | frontend |
| 2 | US-RES-01 Crear un espacio | Alta | 5 | resource-service |
| 2 | US-RES-02 Editar un espacio | Alta | 3 | resource-service |
| 2 | US-RES-03 Desactivar un espacio | Alta | 5 | resource-service |
| 2 | US-RES-04 Buscar espacios | Alta | 5 | resource-service |
| 2 | US-RES-05 Ver detalle de un espacio | Alta | 2 | resource-service |
| 2 | US-FE-02 Pantallas de catálogo | Alta | 5 | frontend |
| 2 | US-GW-02 Documentación unificada de las APIs | Media | 5 | api-gateway |
| 3 | US-BKG-08 Ver el precio de mi reserva | Alta | 5 | booking-service |
| 3 | US-BKG-01 Consultar disponibilidad | Alta | 5 | booking-service |
| 3 | US-BKG-02 Reservar un espacio | Alta | 8 | booking-service |
| 3 | US-BKG-05 Ver mis reservas | Alta | 2 | booking-service |
| 4 | US-BKG-03 Pagar y confirmar | Alta | 5 | booking-service |
| 4 | US-BKG-04 Cancelar una reserva | Alta | 5 | booking-service |
| 4 | US-BKG-06 Expiración automática | Alta | 3 | booking-service |
| 4 | US-FE-03 Pantallas de reserva y pago | Alta | 8 | frontend |
| 5 | US-BKG-09 Publicar eventos (outbox) | Alta | 5 | booking-service |
| 5 | US-NOT-01 Aviso de cambios en mi reserva | Alta | 8 | notification-service |
| 6 | US-AUTH-03 Renovar sesión | Alta | 8 | auth-service |
| 6 | US-AUTH-04 Cerrar sesión | Media | 2 | auth-service |
| 7 | US-BKG-07 Administrar todas las reservas | Media | 3 | booking-service |
| 7 | US-NOT-02 Recordatorio previo | Media | 5 | notification-service |
| 7 | US-NOT-03 Ver mis notificaciones | Baja | 2 | notification-service |
| 7 | US-AUTH-05 Gestionar roles | Baja | 3 | auth-service |
| 7 | US-FE-04 Mis reservas, notificaciones y administración | Media | 3 | frontend |

Puntos por corte: 0 = 6 · 1 = 18 · 2 = 30 · 3 = 20 · 4 = 21 · 5 = 13 · 6 = 10 · 7 = 16.

## Etiquetas en GitHub
`story`, `epic:auth|resources|bookings|notifications|platform`, `priority:alta|media|baja`, `points:2|3|5|8`, `corte:0` a `corte:7`.
El proyecto de la organización tiene los campos **Prioridad**, **Puntos**, **Corte** y **Estado** (Backlog, Listo, En curso, En revisión, Hecho).

## Definición de listo (para tomar una historia)
Tiene criterios de aceptación, reglas `RN-*` citadas, puntos ≤ 8 y sin dependencias bloqueantes.
Definición de hecho: ver [CLAUDE.md](../CLAUDE.md).
