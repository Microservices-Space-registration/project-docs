# Épica E4: Notificaciones
Servicio: `notification-service` (MongoDB + RabbitMQ) · Reglas: [notifications.md](../business-rules/notifications.md)

---

## US-NOT-01 · Aviso de cambios en mi reserva
**Prioridad:** Alta · **Puntos:** 8 · **Servicio:** notification-service · **Reglas:** RN-NOT-01, RN-NOT-02, RN-NOT-03, RN-NOT-05

**Yo como** usuario **necesito poder** ser avisado cuando mi reserva se confirma, cancela o expira **para** estar informado, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Confirmación
  Cuando se publica BookingConfirmed
  Entonces se registra una notificación (canal EMAIL simulado) para ese usuario

CA-2 Cancelación y expiración
  Cuando se publica BookingCancelled o BookingExpired
  Entonces se registra la notificación correspondiente

CA-3 Evento duplicado
  Cuando el mismo evento (mismo eventId) llega dos veces
  Entonces se registra una sola notificación

CA-4 Fallo de procesamiento
  Cuando el procesamiento falla 3 veces seguidas
  Entonces el mensaje va a la cola de mensajes muertos (DLQ)
```

## US-NOT-02 · Recordatorio previo
**Prioridad:** Media · **Puntos:** 5 · **Servicio:** notification-service · **Reglas:** RN-NOT-04

**Yo como** usuario **necesito poder** recibir un recordatorio 24 horas antes de mi reserva **para** no olvidarla, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Recordatorio enviado
  Dado una reserva CONFIRMED que empieza en 24 horas
  Cuando corre el proceso de recordatorios
  Entonces se registra una notificación REMINDER

CA-2 Una sola vez
  Cuando el proceso corre de nuevo
  Entonces no se duplica el recordatorio

CA-3 Reserva cancelada antes del recordatorio
  Entonces no se envía recordatorio
```

## US-NOT-03 · Ver mis notificaciones
**Prioridad:** Baja · **Puntos:** 2 · **Servicio:** notification-service · **Reglas:** RN-NOT-06

**Yo como** usuario **necesito poder** consultar mis notificaciones **para** revisar lo que me avisaron, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Solo las mías
  Cuando listo notificaciones
  Entonces solo veo las dirigidas a mí, más recientes primero y paginadas
```
