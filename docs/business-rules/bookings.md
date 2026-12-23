# Reglas de negocio: Reservas y precios
Servicio: `booking-service`. Historias: [E3](../user-stories/E3-reservas.md)

## Validación de la franja
| ID | Regla |
|---|---|
| RN-BKG-01 | La franja es `[inicio, fin)`, ambos en múltiplos de 30 minutos, duración mínima 30 min y máxima 8 h, y dentro de un mismo día local del espacio. Se recibe y almacena en UTC. |
| RN-BKG-02 | Dos reservas del mismo espacio no pueden solaparse si están en `PENDING` o `CONFIRMED`. Franjas contiguas (fin = inicio) están permitidas. Lo garantiza la base de datos, no solo el código (ver [ADR-0004](../adr/0004-no-solapamiento-en-bd.md)). |
| RN-BKG-03 | No se reserva en el pasado. Antelación mínima: 1 hora. Antelación máxima: 90 días. |
| RN-BKG-04 | La franja debe estar completa dentro de un rango de apertura del espacio (RN-RES-03). |
| RN-BKG-05 | El número de asistentes debe ser ≥ 1 y ≤ capacidad del espacio. |
| RN-BKG-06 | Un usuario puede tener como máximo 5 reservas futuras en `PENDING` o `CONFIRMED`. |
| RN-BKG-07 | Al crear la reserva se guarda una copia (snapshot) del nombre, precio por hora y zona horaria del espacio. El espacio debe estar `ACTIVE`. Si `resource-service` no responde, se rechaza la reserva con 503 (no se asume nada). |

## Ciclo de vida
| ID | Regla |
|---|---|
| RN-BKG-08 | Una reserva nace `PENDING` y expira a los 10 minutos si no se paga, pasando a `EXPIRED`. |
| RN-BKG-09 | Pagar una reserva `PENDING` vigente la pasa a `CONFIRMED`. El pago exige cabecera `Idempotency-Key`: repetir la misma clave devuelve el resultado original sin cobrar otra vez. Pagar una reserva `EXPIRED` o `CANCELLED` da 409. |
| RN-BKG-10 | Solo el dueño puede cancelar su reserva (para otros usuarios responde 404). Se puede cancelar en `PENDING` o `CONFIRMED` y solo antes de la hora de inicio. |
| RN-BKG-11 | Reembolso al cancelar una reserva `CONFIRMED` según anticipación respecto al inicio: ≥ 24 h = 100%, ≥ 2 h y < 24 h = 50%, < 2 h = 0%. Cancelar una `PENDING` no genera reembolso porque no se pagó. |
| RN-BKG-12 | `ADMIN` puede cancelar cualquier reserva futura y el reembolso es siempre 100%. |
| RN-BKG-13 | Transiciones válidas: `PENDING→CONFIRMED`, `PENDING→EXPIRED`, `PENDING→CANCELLED`, `CONFIRMED→CANCELLED`, `CONFIRMED→COMPLETED` (cuando termina la franja). Cualquier otra se rechaza con 409. |
| RN-BKG-14 | Cada cambio de estado a `CONFIRMED`, `CANCELLED` o `EXPIRED` publica un evento de dominio. El evento se guarda en la misma transacción que el cambio de estado (outbox, ver [ADR-0003](../adr/0003-mensajeria-y-outbox.md)). |

## Precios
Se calcula por franjas de 30 minutos y al crear la reserva. El resultado queda congelado en la reserva.

| ID | Regla |
|---|---|
| RN-PRC-01 | Precio base de una franja = precio por hora / 2. |
| RN-PRC-02 | Recargos aditivos por franja, en hora local: **hora pico** 18:00 a 22:00 = +25%; **fin de semana** (sábado y domingo) = +15%. Si aplican ambos, +40%. |
| RN-PRC-03 | Descuento del 10% sobre el total si la reserva dura 4 horas o más. |
| RN-PRC-04 | Se suma todo, se aplica el descuento y se redondea una sola vez al peso entero (`HALF_UP`). |

Ejemplos (precio base 50.000/h):

| Caso | Cálculo | Total |
|---|---|---|
| Lunes 10:00-12:00 | 4 × 25.000 | 100.000 |
| Lunes 18:00-20:00 | 4 × 25.000 × 1,25 | 125.000 |
| Sábado 10:00-14:00 | 8 × 25.000 × 1,15 = 230.000, menos 10% | 207.000 |
