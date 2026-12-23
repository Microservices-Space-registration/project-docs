# Épica E2: Catálogo de espacios
Servicio: `resource-service` (MongoDB) · Reglas: [resources.md](../business-rules/resources.md)

---

## US-RES-01 · Crear un espacio
**Prioridad:** Alta · **Puntos:** 5 · **Servicio:** resource-service · **Reglas:** RN-RES-01, RN-RES-02, RN-RES-03, RN-RES-04, RN-RES-09

**Yo como** administrador **necesito poder** publicar un espacio con sus atributos, horario y precio **para** que los usuarios puedan reservarlo, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Creación exitosa
  Dado que soy ADMIN
  Cuando creo "Sala Andes", tipo MEETING_ROOM, capacidad 10, precio 50000 por hora,
         horario lunes a viernes 08:00-20:00, atributos {"proyector": true, "pizarra": true}
  Entonces recibo 201 y el espacio queda ACTIVE

CA-2 Usuario sin permisos
  Dado que soy USER
  Cuando intento crear un espacio
  Entonces recibo 403

CA-3 Datos inválidos
  Cuando envío capacidad 0, precio negativo o un horario no alineado a 30 minutos
  Entonces recibo 400

CA-4 Nombre duplicado
  Cuando creo un espacio con un nombre ya existente
  Entonces recibo 409
```

## US-RES-02 · Editar un espacio
**Prioridad:** Alta · **Puntos:** 3 · **Servicio:** resource-service · **Reglas:** RN-RES-05, RN-RES-09

**Yo como** administrador **necesito poder** modificar los datos de un espacio **para** mantenerlos actualizados, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Edición exitosa
  Cuando un ADMIN cambia precio, capacidad, horario o atributos
  Entonces recibe 200 con el espacio actualizado

CA-2 Tipo e id inmutables
  Cuando intenta cambiar el tipo o el id
  Entonces recibe 400

CA-3 Cambio de precio no afecta reservas existentes
  Dado una reserva confirmada a 50000/h
  Cuando el administrador sube el precio a 60000/h
  Entonces la reserva existente conserva su precio de 50000/h
```

## US-RES-03 · Desactivar un espacio
**Prioridad:** Alta · **Puntos:** 5 · **Servicio:** resource-service · **Reglas:** RN-RES-06, RN-RES-07

**Yo como** administrador **necesito poder** retirar un espacio del catálogo **para** que no reciba nuevas reservas, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Desactivación sin reservas futuras
  Dado un espacio sin reservas futuras PENDING o CONFIRMED
  Cuando lo desactivo
  Entonces su estado es INACTIVE y deja de aparecer en búsquedas

CA-2 Desactivación con reservas futuras
  Dado un espacio con reservas futuras CONFIRMED
  Cuando intento desactivarlo
  Entonces recibo 409 con la lista de reservas que lo bloquean

CA-3 Booking no disponible
  Cuando booking-service no responde
  Entonces recibo 503 y el espacio sigue ACTIVE
```

## US-RES-04 · Buscar espacios
**Prioridad:** Alta · **Puntos:** 5 · **Servicio:** resource-service · **Reglas:** RN-RES-08

**Yo como** usuario **necesito poder** filtrar espacios por tipo, capacidad mínima y atributos **para** encontrar el adecuado, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Filtro combinado
  Cuando busco tipo=MEETING_ROOM, capacidadMin=8 y proyector=true
  Entonces obtengo solo espacios ACTIVE que cumplen todos los filtros

CA-2 Paginación
  Entonces la respuesta es paginada (20 por defecto, máximo 50)

CA-3 Sin resultados
  Cuando ningún espacio cumple
  Entonces recibo 200 con lista vacía
```

## US-RES-05 · Ver detalle de un espacio
**Prioridad:** Alta · **Puntos:** 2 · **Servicio:** resource-service · **Reglas:** RN-RES-06

**Yo como** usuario **necesito poder** ver horario, capacidad, atributos y precio de un espacio **para** decidir si reservo, **siguiendo estos criterios de aceptación:**

```gherkin
CA-1 Detalle completo
  Cuando consulto un espacio ACTIVE
  Entonces recibo nombre, tipo, capacidad, precio, zona horaria, horario y atributos

CA-2 Espacio inexistente o inactivo
  Cuando consulto un id que no existe o está INACTIVE
  Entonces recibo 404
```
