# Visión del proyecto: Sistema de reservas de espacios

## Qué es
Plataforma web para **reservar salas y espacios por franjas horarias** (salas de reuniones, aulas, coworking, canchas). Un administrador publica los espacios; los usuarios los buscan, reservan, pagan (simulado) y reciben notificaciones.

## Por qué este dominio
Tiene reglas de negocio reales (solapamientos, horarios, cancelaciones, precios dinámicos), concurrencia (dos usuarios quieren el mismo horario) y eventos asíncronos (notificaciones). Eso justifica microservicios, bases relacionales y no relacionales, y patrones de diseño.

## Actores
| Actor | Descripción |
|---|---|
| Visitante | Sin sesión. Solo puede registrarse, iniciar sesión y ver el catálogo. |
| Usuario (`USER`) | Autenticado. Reserva, paga, cancela y consulta lo suyo. |
| Administrador (`ADMIN`) | Gestiona espacios y ve/cancela cualquier reserva. |
| Sistema | Procesos automáticos: expirar reservas pendientes, enviar recordatorios. |

## Glosario
- **Espacio (Resource):** sala o lugar reservable.
- **Reserva (Booking):** bloqueo de un espacio durante una franja `[inicio, fin)`.
- **Franja (slot):** bloque de 30 minutos, unidad mínima de reserva.
- **Retención (hold):** reserva `PENDING` que bloquea el horario hasta que se paga o expira.
- **Evento de dominio:** hecho ocurrido (`BookingConfirmed`) publicado en el broker.

## Alcance v1 (MVP)
Registro y login con JWT, catálogo de espacios, reserva con pago simulado, cancelación con reembolso, notificaciones simuladas (registro en BD, no email real).

## Fuera de alcance v1
Pasarela de pago real, envío real de email/SMS, reservas recurrentes, lista de espera, múltiples monedas, app móvil, límite de peticiones (rate limit) y métricas o trazas distribuidas. CORS no hace falta: el navegador llama siempre al mismo origen (nginx del frontend hace proxy de `/api`).

## Supuestos (confirmar o corregir)
1. Moneda única: **COP**, sin decimales.
2. Cada espacio tiene su zona horaria (por defecto `America/Bogota`). Todo se almacena en UTC.
3. El pago es un endpoint simulado que siempre aprueba (la tasa de fallos se puede configurar para pruebas).
4. Un administrador inicial se crea con un seed controlado por variables de entorno.

## Mapa de documentación
- Historias de usuario: [user-stories/](user-stories/)
- Reglas de negocio: [business-rules/](business-rules/)
- Arquitectura: [architecture.md](architecture.md)
- Decisiones: [adr/](adr/)
- Guía para agentes de IA: [../CLAUDE.md](../CLAUDE.md)

## Trazabilidad
Historia `US-*` → reglas `RN-*` → pruebas. Cada historia lista las reglas que la gobiernan; cada prueba automatizada nombra el criterio que cubre. **Si un agente necesita una regla que no existe, debe proponerla en `business-rules/` antes de codificarla.**
