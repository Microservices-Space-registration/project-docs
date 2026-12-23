# Épica E3: Reservas y pagos
Servicio: `booking-service` (PostgreSQL) · Reglas: [bookings.md](../business-rules/bookings.md)

---

## US-BKG-01 · Consultar disponibilidad
**Prioridad:** Alta · **Puntos:** 5 · **Servicio:** booking-service · **Reglas:** RN-BKG-01, RN-BKG-02, RN-BKG-04

**Yo como** usuario **necesito poder** ver las franjas libres de un espacio en un día **para** elegir mi horario, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Día con reservas
  Dado que "Sala Andes" tiene una reserva CONFIRMED de 10:00 a 12:00
  Cuando consulto su disponibilidad del día
  Entonces 10:00-12:00 aparece ocupado y el resto del horario de apertura libre

CA-2 Retención pendiente cuenta como ocupado
  Dado una reserva PENDING vigente de 14:00 a 15:00
  Entonces 14:00-15:00 aparece ocupado

CA-3 Reservas EXPIRED o CANCELLED no ocupan
  Entonces su franja aparece libre
```

## US-BKG-02 · Reservar un espacio
**Prioridad:** Alta · **Puntos:** 8 · **Servicio:** booking-service · **Reglas:** RN-BKG-01 a RN-BKG-08

**Yo como** usuario autenticado **necesito poder** reservar un espacio en una franja **para** asegurar su uso, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Reserva exitosa crea una retención
  Dado que el espacio está libre mañana 10:00-12:00
  Cuando reservo con 6 asistentes
  Entonces recibo 201 con estado PENDING, precio calculado y hora de expiración (+10 min)

CA-2 Solapamiento
  Dado una reserva PENDING o CONFIRMED de 10:00 a 12:00
  Cuando reservo 11:00-13:00
  Entonces recibo 409

CA-3 Franjas contiguas permitidas
  Dado una reserva de 10:00 a 12:00
  Cuando reservo 12:00-13:00
  Entonces recibo 201

CA-4 Concurrencia
  Cuando dos usuarios reservan la misma franja en el mismo instante
  Entonces exactamente uno recibe 201 y el otro 409

CA-5 Fuera de horario
  Cuando reservo 19:00-21:00 y el espacio cierra a las 20:00
  Entonces recibo 422

CA-6 Capacidad excedida
  Cuando indico 12 asistentes en un espacio de capacidad 10
  Entonces recibo 422

CA-7 Límite por usuario
  Dado que ya tengo 5 reservas activas futuras
  Cuando intento una sexta
  Entonces recibo 422

CA-8 Franja inválida (pasado, <1 h de antelación, >90 días, no múltiplo de 30 min, >8 h)
  Entonces recibo 422

CA-9 Espacio inactivo o resource-service caído
  Entonces recibo 404 si está inactivo y 503 si no responde
```

## US-BKG-03 · Pagar y confirmar
**Prioridad:** Alta · **Puntos:** 5 · **Servicio:** booking-service · **Reglas:** RN-BKG-09, RN-BKG-13

**Yo como** usuario **necesito poder** pagar mi reserva pendiente **para** confirmarla, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Pago dentro del plazo
  Dado una reserva PENDING que no ha expirado
  Cuando la pago con una Idempotency-Key
  Entonces pasa a CONFIRMED

CA-2 Pago repetido (idempotencia)
  Dado una reserva ya CONFIRMED
  Cuando envío el mismo pago con la misma Idempotency-Key
  Entonces recibo 200 con el mismo resultado y no se cobra dos veces

CA-3 Pago tardío o sobre reserva cancelada
  Dado una reserva EXPIRED o CANCELLED
  Cuando intento pagarla
  Entonces recibo 409

CA-4 Sin Idempotency-Key
  Entonces recibo 400
```

## US-BKG-04 · Cancelar una reserva
**Prioridad:** Alta · **Puntos:** 5 · **Servicio:** booking-service · **Reglas:** RN-BKG-10, RN-BKG-11, RN-BKG-13

**Yo como** usuario **necesito poder** cancelar mi reserva **para** liberar el horario y recuperar parte del pago, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Reembolso según anticipación (esquema)
  Dado una reserva CONFIRMED que empieza en <anticipacion>
  Cuando la cancelo
  Entonces el reembolso es <reembolso>
  | anticipacion | reembolso |
  | 48 horas     | 100%      |
  | 10 horas     | 50%       |
  | 1 hora       | 0%        |

CA-2 Cancelar una PENDING
  Entonces pasa a CANCELLED sin reembolso

CA-3 Reserva ajena
  Cuando cancelo una reserva de otro usuario siendo USER
  Entonces recibo 404

CA-4 Reserva ya iniciada
  Cuando cancelo una reserva cuya hora de inicio ya pasó
  Entonces recibo 409
```

## US-BKG-05 · Ver mis reservas
**Prioridad:** Alta · **Puntos:** 2 · **Servicio:** booking-service · **Reglas:** RN-BKG-13

**Yo como** usuario **necesito poder** listar mis reservas por estado **para** gestionarlas, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Solo las mías
  Cuando listo reservas
  Entonces solo veo las que me pertenecen, paginadas y ordenadas por inicio descendente

CA-2 Filtro por estado
  Cuando filtro por CONFIRMED
  Entonces solo veo reservas CONFIRMED
```

## US-BKG-06 · Expiración automática de retenciones
**Prioridad:** Alta · **Puntos:** 3 · **Servicio:** booking-service · **Reglas:** RN-BKG-08, RN-BKG-13

**Yo como** sistema **necesito poder** expirar reservas PENDING no pagadas **para** liberar el horario, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Retención vencida
  Dado una reserva PENDING creada hace más de 10 minutos
  Cuando corre el proceso de expiración
  Entonces pasa a EXPIRED
  Y el horario vuelve a estar disponible

CA-2 Retención vigente
  Dado una reserva PENDING de menos de 10 minutos
  Entonces no cambia

CA-3 Varias instancias
  Cuando dos instancias ejecutan el proceso a la vez
  Entonces cada reserva se expira una sola vez
```

## US-BKG-07 · Administrar todas las reservas
**Prioridad:** Media · **Puntos:** 3 · **Servicio:** booking-service · **Reglas:** RN-BKG-12

**Yo como** administrador **necesito poder** ver y cancelar cualquier reserva **para** resolver incidencias, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Listado global
  Cuando un ADMIN lista reservas
  Entonces ve las de todos los usuarios, con filtros por espacio, usuario y estado

CA-2 Cancelación administrativa
  Cuando un ADMIN cancela una reserva CONFIRMED futura
  Entonces el reembolso es 100% sin importar la anticipación

CA-3 Un USER intenta usar estos endpoints
  Entonces recibe 403
```

## US-BKG-08 · Ver el precio de mi reserva
**Prioridad:** Alta · **Puntos:** 5 · **Servicio:** booking-service · **Reglas:** RN-PRC-01 a RN-PRC-04, RN-BKG-07

**Yo como** usuario **necesito poder** conocer el precio exacto de una franja antes de pagar **para** saber cuánto voy a cobrar, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Cotización sin reservar
  Cuando consulto el precio de un espacio y franja
  Entonces recibo el total y el desglose (base, recargos, descuento)

CA-2 Ejemplos de cálculo (precio base 50.000/h)
  | franja               | total   |
  | Lunes 10:00-12:00    | 100.000 |
  | Lunes 18:00-20:00    | 125.000 |
  | Sábado 10:00-14:00   | 207.000 |

CA-3 Precio congelado
  Entonces la reserva guarda el precio calculado y no cambia si el espacio cambia de tarifa

CA-4 Redondeo
  Entonces el redondeo a peso entero se aplica una sola vez, al final (HALF_UP)
```

## US-BKG-09 · Publicar eventos de reserva de forma fiable
**Prioridad:** Alta · **Puntos:** 5 · **Servicio:** booking-service · **Reglas:** RN-BKG-14

**Yo como** sistema **necesito poder** publicar un evento cada vez que una reserva se confirma, cancela o expira **para** que otros servicios reaccionen sin perder mensajes, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Evento junto al cambio de estado
  Cuando una reserva cambia a CONFIRMED, CANCELLED o EXPIRED
  Entonces el evento se guarda en la tabla outbox en la misma transacción

CA-2 Transacción revertida
  Cuando la transacción falla
  Entonces no se publica ningún evento

CA-3 Broker caído
  Cuando RabbitMQ no está disponible
  Entonces los eventos quedan pendientes y se publican al volver, sin perderse

CA-4 Contrato
  Entonces el evento cumple el contrato de docs/architecture.md y lleva un eventId único
```
