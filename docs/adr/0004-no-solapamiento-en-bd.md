# ADR-0004: Evitar solapamientos con una restricción de exclusión en PostgreSQL

- Estado: aceptada

## Contexto
RN-BKG-02 exige que dos usuarios no reserven la misma franja. Comprobar "¿hay solape?" en código y luego insertar tiene una condición de carrera: ambos pasan la comprobación.

## Decisión
La tabla `bookings` tiene una restricción de exclusión sobre el rango de tiempo, solo para estados que ocupan el horario:

```sql
CREATE EXTENSION IF NOT EXISTS btree_gist;
ALTER TABLE bookings ADD CONSTRAINT no_overlap
  EXCLUDE USING gist (resource_id WITH =, tstzrange(starts_at, ends_at, '[)') WITH &&)
  WHERE (status IN ('PENDING', 'CONFIRMED'));
```
El servicio traduce la violación a HTTP 409. Una prueba de integración con Testcontainers lanza reservas concurrentes y exige exactamente un ganador.

## Alternativas descartadas
- Bloqueo pesimista del espacio: serializa todas las reservas de un espacio y no protege si otro proceso inserta.
- Bloqueo optimista con versión: no aplica, porque no hay una fila previa que versionar.

## Consecuencias
- (+) La regla se cumple aunque haya varias instancias o errores en el código.
- (−) Ata `booking-service` a PostgreSQL (aceptado, ya es la decisión del ADR-0001).
