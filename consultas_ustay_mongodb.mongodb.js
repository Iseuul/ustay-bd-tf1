//Búsqueda con filtro de comparación ($lte) y consulta directa sobre array
use("ustay_nosql");
db.publicaciones.aggregate([
  {
    $match: {
      distrito: "San Miguel",
      estado: "Disponible",
      precio_mensual: { $lte: 800 },
      "servicios.nombre": "Wi-Fi"
    }
  },
  {
    $project: {
      _id: 0,
      "Habitación ID": "$id_habitacion_sql",
      "Distrito": "$distrito",
      "Precio mensual": "$precio_mensual",
      "Propietario": "$propietario.nombre",
      "Servicios": "$servicios.nombre"
    }
  },
  { $sort: { "Precio mensual": 1 } }
]);

//Estadísticas de precios por distrito ($match, $group, $project, $sort)
use("ustay_nosql");
db.publicaciones.aggregate([
  { $match: { estado: "Disponible" } },
  {
    $group: {
      _id: "$distrito",
      total_disponibles: { $sum: 1 },
      precio_promedio: { $avg: "$precio_mensual" },
      precio_minimo: { $min: "$precio_mensual" },
      precio_maximo: { $max: "$precio_mensual" }
    }
  },
  {
    $project: {
      _id: 0,
      "Distrito": "$_id",
      "Total disponibles": "$total_disponibles",
      "Precio promedio": "$precio_promedio",
      "Precio mínimo": "$precio_minimo",
      "Precio máximo": "$precio_maximo"
    }
  },
  { $sort: { "Precio promedio": 1 } }
]);

//Actualización de calificación promedio en publicaciones con updateOne()
use("ustay_nosql");
db.publicaciones.updateOne(
  { id_habitacion_sql: 1 },
  { $set: { calificacion_promedio: 4.9 } }
);

//Ranking de oferta y calificación por universidad cercana ($match, $group, $project, $sort)
use("ustay_nosql");
db.publicaciones.aggregate([
  { $match: { estado: "Disponible" } },
  {
    $group: {
      _id: "$universidad_cercana",
      habitaciones_disponibles: { $sum: 1 },
      precio_promedio: { $avg: "$precio_mensual" },
      calificacion_media: { $avg: "$calificacion_promedio" }
    }
  },
  {
    $project: {
      _id: 0,
      "Universidad cercana": "$_id",
      "Habitaciones disponibles": "$habitaciones_disponibles",
      "Precio promedio": "$precio_promedio",
      "Calificación media": "$calificacion_media"
    }
  },
  { $sort: { "Calificación media": -1 } }
]);

//Búsqueda con operador $in y subdocumento reglas
use("ustay_nosql");
db.publicaciones.aggregate([
  {
    $match: {
      estado: "Disponible",
      distrito: { $in: ["San Miguel", "Santiago de Surco", "Pueblo Libre"] },
      "reglas.visitas": true
    }
  },
  {
    $project: {
      _id: 0,
      "Habitación ID": "$id_habitacion_sql",
      "Distrito": "$distrito",
      "Precio mensual": "$precio_mensual",
      "Permite visitas": "$reglas.visitas",
      "Permite mascotas": "$reglas.mascotas",
      "Hora límite": "$reglas.hora_limite"
    }
  },
  { $sort: { "Precio mensual": 1 } }
]);


//Conteo y promedio de reseñas positivas por distrito embebido y tipo ($match, $group, $project, $sort)
use("ustay_nosql");
db.resenias.aggregate([
  { $match: { calificacion: { $gte: 4 } } },
  {
    $group: {
      _id: { distrito: "$habitacion.distrito", tipo_resenia: "$tipo_resenia" },
      total_resenias_positivas: { $sum: 1 },
      calificacion_promedio: { $avg: "$calificacion" }
    }
  },
  {
    $project: {
      _id: 0,
      "Distrito": "$_id.distrito",
      "Tipo de reseña": "$_id.tipo_resenia",
      "Total reseñas positivas": "$total_resenias_positivas",
      "Calificación promedio": "$calificacion_promedio"
    }
  },
  { $sort: { "Total reseñas positivas": -1 } }

]);

//Reporte de cartera de habitaciones por propietario y estado ($group, $project, $sort)
use("ustay_nosql");
db.publicaciones.aggregate([
  {
    $group: {
      _id: { propietario: "$propietario.nombre", estado: "$estado" },
      cantidad_habitaciones: { $sum: 1 },
      precio_promedio: { $avg: "$precio_mensual" }
    }
  },
  {
    $project: {
      _id: 0,
      "Propietario": "$_id.propietario",
      "Estado": "$_id.estado",
      "Cantidad de habitaciones": "$cantidad_habitaciones",
      "Precio promedio": "$precio_promedio"
    }
  },
  { $sort: { "Cantidad de habitaciones": -1 } }
]);

//Actualización del precio mensual de una habitación con updateOne()
use("ustay_nosql");
db.publicaciones.updateOne(
  { id_habitacion_sql: 1 },
  { $set: { precio_mensual: 760 } }
);

//Reporte de reseñas negativas de estudiantes sin respuesta por propietario ($match, $group, $project, $sort)
use("ustay_nosql");
db.resenias.aggregate([
  { $match: { "autor.rol": "estudiante", calificacion: { $lte: 3 }, respuesta: null } },
  {
    $group: {
      _id: "$habitacion.propietario",
      resenias_sin_respuesta: { $sum: 1 },
      peor_calificacion: { $min: "$calificacion" }
    }
  },
  {
    $project: {
      _id: 0,
      "Propietario": "$_id",
      "Reseñas sin respuesta": "$resenias_sin_respuesta",
      "Peor calificación": "$peor_calificacion"
    }
  },
  { $sort: { "Reseñas sin respuesta": -1, "Peor calificación": 1 } }
]);

//Top 3 habitaciones verificadas con baño propio ($match, $and, $project, $sort, $limit)
use("ustay_nosql");
db.publicaciones.aggregate([
  {
    $match: {
      $and: [
        { estado: "Disponible" },
        { "propietario.verificado": true },
        { bano_propio: true },
        { calificacion_promedio: { $gte: 4.0 } }
      ]
    }
  },
  {
    $project: {
      _id: 0,
      "Habitación ID": "$id_habitacion_sql",
      "Distrito": "$distrito",
      "Universidad cercana": "$universidad_cercana",
      "Precio mensual": "$precio_mensual",
      "Calificación promedio": "$calificacion_promedio"
    }
  },
  { $sort: { "Precio mensual": 1 } },
  { $limit: 3 }
]);

