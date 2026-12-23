# Reglas de negocio: Espacios
Servicio: `resource-service`. Historias: [E2](../user-stories/E2-espacios.md)

| ID | Regla |
|---|---|
| RN-RES-01 | Un espacio tiene: nombre (único, 3 a 80 caracteres), tipo, capacidad entera ≥ 1, precio por hora, zona horaria, horario semanal, atributos y estado. |
| RN-RES-02 | Tipos permitidos: `MEETING_ROOM`, `CLASSROOM`, `COWORKING`, `SPORTS_COURT`, `OTHER`. |
| RN-RES-03 | El horario semanal define por día de la semana cero o más rangos `[apertura, cierre)` en hora local del espacio, alineados a 30 minutos. Un día sin rangos está cerrado. |
| RN-RES-04 | El precio por hora es un entero > 0 en COP. Los atributos son pares clave-valor libres (booleanos, números o textos) y por eso este servicio usa MongoDB. |
| RN-RES-05 | Editar precio, capacidad u horario no afecta reservas ya creadas (ver RN-BKG-07). El tipo y el id no se pueden cambiar. |
| RN-RES-06 | Los espacios no se borran: se desactivan (`INACTIVE`). Un espacio inactivo no aparece en búsquedas, devuelve 404 a usuarios y no admite nuevas reservas. |
| RN-RES-07 | No se puede desactivar un espacio con reservas futuras `PENDING` o `CONFIRMED` (409). `resource-service` lo consulta a `booking-service`. |
| RN-RES-08 | La búsqueda solo devuelve espacios `ACTIVE`, siempre paginada (máximo 50 por página, 20 por defecto). Los filtros se combinan con AND. |
| RN-RES-09 | Solo `ADMIN` puede crear, editar y desactivar. Cualquier usuario autenticado puede leer. |
