# Reglas de negocio: Notificaciones
Servicio: `notification-service`. Historias: [E4](../user-stories/E4-notificaciones.md)

| ID | Regla |
|---|---|
| RN-NOT-01 | Se genera una notificación por cada evento `BookingConfirmed`, `BookingCancelled` y `BookingExpired`. El canal es `EMAIL` simulado: se guarda en MongoDB y se escribe en el log, sin enviar correo real. |
| RN-NOT-02 | El consumidor es idempotente: un `eventId` ya procesado se ignora. |
| RN-NOT-03 | Ante un fallo se reintenta 3 veces con espera creciente; luego el mensaje pasa a la cola de mensajes muertos (DLQ) para revisión manual. |
| RN-NOT-04 | Un recordatorio `REMINDER` se envía una sola vez, 24 h antes del inicio, solo para reservas que sigan `CONFIRMED`. |
| RN-NOT-05 | El evento lleva copia de lo necesario (email del usuario, nombre del espacio, franja) para que este servicio no tenga que consultar a otros. |
| RN-NOT-06 | Un usuario solo ve sus propias notificaciones. |
