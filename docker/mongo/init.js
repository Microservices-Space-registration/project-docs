// Se ejecuta solo la primera vez que se crea el volumen de MongoDB.
// Un usuario por servicio con permisos únicamente sobre su base.
function crearUsuario(base, usuario, clave) {
  db.getSiblingDB(base).createUser({
    user: usuario,
    pwd: clave,
    roles: [{ role: 'readWrite', db: base }],
  });
}

crearUsuario('resourcedb', 'resource', process.env.RESOURCE_DB_PASSWORD);
crearUsuario('notificationdb', 'notification', process.env.NOTIFICATION_DB_PASSWORD);
