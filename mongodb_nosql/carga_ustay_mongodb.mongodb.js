// ============================================================
// CREACIÓN DE COLECCIONES Y CARGA DE DATOS (MongoDB - ustay_nosql)
// ============================================================
use("ustay_nosql");

db.publicaciones.drop();
db.resenias.drop();

// 1. Colección publicaciones con validación JSON Schema
db.createCollection("publicaciones", {
  validationLevel: "strict",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["id_habitacion_sql", "distrito", "universidad_cercana", "precio_mensual", "bano_propio", "estado", "propietario", "reglas", "servicios"],
      properties: {
        id_habitacion_sql: { bsonType: "int", minimum: 1 },
        distrito: { bsonType: "string" },
        universidad_cercana: { bsonType: "string" },
        precio_mensual: { bsonType: "number", minimum: 100 },
        bano_propio: { bsonType: "bool" },
        estado: { enum: ["Disponible", "Ocupada", "Inactiva"] },
        calificacion_promedio: { bsonType: "number", minimum: 0, maximum: 5 },
        propietario: {
          bsonType: "object",
          required: ["nombre", "verificado"],
          properties: {
            nombre: { bsonType: "string" },
            verificado: { bsonType: "bool" }
          }
        },
        reglas: {
          bsonType: "object",
          required: ["visitas", "mascotas"],
          additionalProperties: true,
          properties: {
            visitas: { bsonType: "bool" },
            mascotas: { bsonType: "bool" },
            hora_limite: { bsonType: ["string", "null"] }
          }
        },
        servicios: {
          bsonType: "array",
          minItems: 1,
          items: {
            bsonType: "object",
            required: ["nombre", "incluido"],
            properties: {
              nombre: { bsonType: "string" },
              incluido: { bsonType: "bool" },
              costo_extra: { bsonType: "number", minimum: 0 }
            }
          }
        },
        ultimas_resenias: {
          bsonType: "array",
          maxItems: 3,
          items: {
            bsonType: "object",
            required: ["autor", "calificacion", "comentario"],
            properties: {
              autor: { bsonType: "string" },
              calificacion: { bsonType: "int", minimum: 1, maximum: 5 },
              comentario: { bsonType: "string" }
            }
          }
        }
      }
    }
  }
});

// 2. Colección resenias con validación JSON Schema
db.createCollection("resenias", {
  validationLevel: "strict",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["id_contrato_sql", "id_habitacion_sql", "tipo_resenia", "autor", "calificacion", "comentario", "habitacion", "fecha"],
      properties: {
        id_contrato_sql: { bsonType: "int", minimum: 1 },
        id_habitacion_sql: { bsonType: "int", minimum: 1 },
        tipo_resenia: { enum: ["Sobre la habitación", "Sobre el propietario", "Sobre el estudiante"] },
        autor: {
          bsonType: "object",
          required: ["nombre", "rol"],
          additionalProperties: false,
          properties: {
            nombre: { bsonType: "string" },
            rol: { enum: ["estudiante", "propietario"] },
            universidad: { bsonType: ["string", "null"] }
          }
        },
        calificacion: { bsonType: "int", minimum: 1, maximum: 5 },
        comentario: { bsonType: "string", minLength: 5 },
        etiquetas: { bsonType: "array", items: { bsonType: "string" } },
        respuesta: {
          bsonType: ["object", "null"],
          required: ["mensaje", "fecha"],
          properties: {
            mensaje: { bsonType: "string" },
            fecha: { bsonType: "date" }
          }
        },
        habitacion: {
          bsonType: "object",
          required: ["distrito", "propietario"],
          additionalProperties: false,
          properties: {
            distrito: { bsonType: "string" },
            direccion: { bsonType: ["string", "null"] },
            tipo: { enum: ["Individual", "Compartida", null] },
            propietario: { bsonType: "string" }
          }
        },
        fecha: { bsonType: "date" }
      }
    }
  }
});

// Índices estandarizados
db.publicaciones.createIndex({ id_habitacion_sql: 1 }, { unique: true, name: "idx_habitacion_sql_unique" });
db.publicaciones.createIndex({ distrito: 1, precio_mensual: 1, estado: 1 }, { name: "idx_distrito_precio_estado" });
db.resenias.createIndex({ "habitacion.propietario": 1 }, { name: "idx_habitacion_propietario" });
db.resenias.createIndex({ id_contrato_sql: 1, tipo_resenia: 1 }, { unique: true, name: "idx_contrato_tipo_unique" });

// Carga de documentos en publicaciones
db.publicaciones.insertMany([
  {
    id_habitacion_sql: Int32(1),
    distrito: "San Miguel",
    universidad_cercana: "UPC - Campus San Miguel",
    precio_mensual: 750,
    bano_propio: true,
    estado: "Disponible",
    calificacion_promedio: 4.8,
    propietario: { nombre: "Luznibia Sotelo Armas", verificado: true },
    reglas: { visitas: true, mascotas: false, hora_limite: "23:00", ingreso_independiente: true },
    servicios: [
      { nombre: "Wi-Fi", incluido: true, costo_extra: 0 },
      { nombre: "Agua", incluido: true, costo_extra: 0 },
      { nombre: "Luz", incluido: false, costo_extra: 60 },
      { nombre: "Lavandería", incluido: false, costo_extra: 40 }
    ],
    ultimas_resenias: [
      { autor: "Diego Fernández", calificacion: Int32(5), comentario: "Habitación muy limpia y cerca de la universidad." }
    ]
  },
  {
    id_habitacion_sql: Int32(3),
    distrito: "Santiago de Surco",
    universidad_cercana: "UPC - Campus Monterrico",
    precio_mensual: 980,
    bano_propio: true,
    estado: "Disponible",
    calificacion_promedio: 4.5,
    propietario: { nombre: "Oscar Aburto Paredes", verificado: true },
    reglas: { visitas: true, mascotas: true, hora_limite: null, vigilancia_24h: true },
    servicios: [
      { nombre: "Wi-Fi", incluido: true, costo_extra: 0 },
      { nombre: "Agua", incluido: true, costo_extra: 0 },
      { nombre: "Luz", incluido: false, costo_extra: 80 },
      { nombre: "Limpieza", incluido: true, costo_extra: 0 }
    ],
    ultimas_resenias: [
      { autor: "Valeria Mendoza", calificacion: Int32(4), comentario: "Excelente ubicación y edificio seguro." }
    ]
  },
  {
    id_habitacion_sql: Int32(5),
    distrito: "Pueblo Libre",
    universidad_cercana: "PUCP",
    precio_mensual: 680,
    bano_propio: true,
    estado: "Disponible",
    calificacion_promedio: 4.2,
    propietario: { nombre: "Carmen Salazar Díaz", verificado: true },
    reglas: { visitas: false, mascotas: false, hora_limite: "22:30", solo_mujeres: true },
    servicios: [
      { nombre: "Wi-Fi", incluido: true, costo_extra: 0 },
      { nombre: "Agua", incluido: true, costo_extra: 0 },
      { nombre: "Luz", incluido: false, costo_extra: 50 }
    ],
    ultimas_resenias: []
  },
  {
    id_habitacion_sql: Int32(2),
    distrito: "San Miguel",
    universidad_cercana: "UPC - Campus San Miguel",
    precio_mensual: 520,
    bano_propio: false,
    estado: "Ocupada",
    calificacion_promedio: 4.0,
    propietario: { nombre: "Luznibia Sotelo Armas", verificado: true },
    reglas: { visitas: false, mascotas: false, hora_limite: "23:00" },
    servicios: [
      { nombre: "Wi-Fi", incluido: true, costo_extra: 0 },
      { nombre: "Agua", incluido: true, costo_extra: 0 },
      { nombre: "Luz", incluido: true, costo_extra: 0 }
    ],
    ultimas_resenias: []
  }
]);

// Carga de documentos en resenias
db.resenias.insertMany([
  {
    id_contrato_sql: Int32(3),
    id_habitacion_sql: Int32(1),
    tipo_resenia: "Sobre la habitación",
    autor: { nombre: "Diego Fernández Silva", rol: "estudiante", universidad: "PUCP" },
    calificacion: Int32(5),
    comentario: "Habitación muy limpia, iluminada y a pocos minutos caminando de la universidad.",
    etiquetas: ["limpieza", "cercania", "silenciosa"],
    respuesta: { mensaje: "Muchas gracias Diego, siempre bienvenido.", fecha: new Date("2026-08-05T14:00:00Z") },
    habitacion: { distrito: "San Miguel", direccion: "Av. La Marina 2450", tipo: "Individual", propietario: "Luznibia Sotelo Armas" },
    fecha: new Date("2026-08-04T10:30:00Z")
  },
  {
    id_contrato_sql: Int32(3),
    id_habitacion_sql: Int32(1),
    tipo_resenia: "Sobre el propietario",
    autor: { nombre: "Diego Fernández Silva", rol: "estudiante", universidad: "PUCP" },
    calificacion: Int32(5),
    comentario: "Propietaria muy respetuosa y siempre entregó comprobantes puntualmente.",
    etiquetas: ["confiable", "puntualidad", "trato_amable"],
    respuesta: null,
    habitacion: { distrito: "San Miguel", direccion: "Av. La Marina 2450", tipo: "Individual", propietario: "Luznibia Sotelo Armas" },
    fecha: new Date("2026-08-04T10:35:00Z")
  },
  {
    id_contrato_sql: Int32(2),
    id_habitacion_sql: Int32(3),
    tipo_resenia: "Sobre la habitación",
    autor: { nombre: "Valeria Mendoza Cruz", rol: "estudiante", universidad: "UPC - Campus Monterrico" },
    calificacion: Int32(3),
    comentario: "Buena ubicación pero el Wi-Fi se desconectaba en horario nocturno.",
    etiquetas: ["cercania", "internet_lento"],
    respuesta: null,
    habitacion: { distrito: "Santiago de Surco", direccion: "Av. Primavera 1820", tipo: "Individual", propietario: "Oscar Aburto Paredes" },
    fecha: new Date("2026-09-20T18:15:00Z")
  },
  {
    id_contrato_sql: Int32(1),
    id_habitacion_sql: Int32(5),
    tipo_resenia: "Sobre la habitación",
    autor: { nombre: "Camila Torres Vargas", rol: "estudiante", universidad: "Universidad de Lima" },
    calificacion: Int32(2),
    comentario: "Las reglas de horario eran más estrictas de lo indicado en el anuncio.",
    etiquetas: ["reglas_estrictas", "poca_flexibilidad"],
    respuesta: null,
    habitacion: { distrito: "Pueblo Libre", direccion: "Jr. Bolívar 540", tipo: "Individual", propietario: "Carmen Salazar Díaz" },
    fecha: new Date("2026-10-10T16:00:00Z")
  }
]);

print("Publicaciones insertadas: " + db.publicaciones.countDocuments());
print("Reseñas insertadas: " + db.resenias.countDocuments());
