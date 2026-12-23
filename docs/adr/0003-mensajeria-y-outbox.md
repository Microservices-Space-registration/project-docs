# ADR-0003: RabbitMQ para eventos y Transactional Outbox

- Estado: aceptada

## Contexto
Confirmar, cancelar o expirar una reserva debe disparar notificaciones sin que `booking-service` dependa de `notification-service`. Escribir en la base y publicar en el broker son dos operaciones que pueden fallar por separado.

## Decisión
- RabbitMQ con exchange `booking.events` (topic), colas durables y DLQ por cola de consumo.
- `booking-service` guarda el evento en la tabla `outbox` dentro de la misma transacción que el cambio de estado. Un publicador periódico lee las filas pendientes, publica y las marca enviadas (entrega *al menos una vez*).
- Los consumidores son idempotentes por `eventId` (RN-NOT-02).

## Alternativas descartadas
- Kafka: sobredimensionado para este volumen y más costoso de operar en local.
- Publicar directamente tras el commit: puede perder eventos si el proceso cae entre ambos pasos.

## Consecuencias
- (+) No se pierden eventos ni se publican eventos de transacciones revertidas.
- (−) Latencia de segundos por el sondeo y duplicados posibles, resueltos con idempotencia.
