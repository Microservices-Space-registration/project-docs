# ADR-0001: Microservicios con una base de datos por servicio

- Estado: aceptada

## Contexto
El proyecto debe demostrar microservicios y bases relacionales y no relacionales. El dominio se divide de forma natural en cuentas, catálogo, reservas y notificaciones.

## Decisión
Cuatro servicios de negocio más un gateway, cada uno dueño exclusivo de su base. PostgreSQL para `auth` y `booking`; MongoDB para `resource` y `notification`. Ningún servicio lee la base de otro: solo REST o eventos.

## Consecuencias
- (+) Cada servicio evoluciona y se escala por separado; la elección de motor responde a la necesidad real de cada uno.
- (−) No hay transacciones entre servicios: se usa consistencia eventual y outbox.
- (−) En desarrollo se usa una instancia de PostgreSQL con dos bases y una de MongoDB con dos bases para ahorrar recursos. Lógicamente siguen separadas, con usuarios distintos.
