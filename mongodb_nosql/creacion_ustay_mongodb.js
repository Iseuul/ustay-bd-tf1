use ('ustay_nosql');

db.publicaciones.drop();
db.resenias.drop();

db.createCollection("publicaciones", {
    "capped": false,
    "validator": {
        "$jsonSchema": {
            "bsonType": "object",
            "title": "publicaciones",
            "properties": {
                "_id": {
                    "bsonType": "objectId"
                },
                "id_habitacion_sql": {
                    "bsonType": "int",
                    "minimum": 1
                },
                "distrito": {
                    "bsonType": "string"
                },
                "universidad_cercana": {
                    "bsonType": "string"
                },
                "precio_mensual": {
                    "bsonType": "number",
                    "minimum": 100
                },
                "bano_propio": {
                    "bsonType": "bool"
                },
                "estado": {
                    "bsonType": "string",
                    "enum": [
                        "Disponible",
                        "Ocupada",
                        "Inactiva"
                    ]
                },
                "calificacion_promedio": {
                    "bsonType": "number",
                    "maximum": 5,
                    "minimum": 0
                },
                "propietario": {
                    "bsonType": "object",
                    "properties": {
                        "nombre": {
                            "bsonType": "string"
                        },
                        "verificado": {
                            "bsonType": "bool"
                        }
                    },
                    "additionalProperties": true,
                    "required": [
                        "nombre",
                        "verificado"
                    ]
                },
                "reglas": {
                    "bsonType": "object",
                    "properties": {
                        "visitas": {
                            "bsonType": "bool"
                        },
                        "mascotas": {
                            "bsonType": "bool"
                        },
                        "hora_limite": {
                            "bsonType": [
                                "string",
                                "null"
                            ]
                        }
                    },
                    "additionalProperties": true,
                    "required": [
                        "visitas",
                        "mascotas"
                    ]
                },
                "servicios": {
                    "bsonType": "array",
                    "additionalItems": true,
                    "items": {
                        "bsonType": "object",
                        "properties": {
                            "nombre": {
                                "bsonType": "string"
                            },
                            "incluido": {
                                "bsonType": "bool"
                            },
                            "costo_extra": {
                                "bsonType": "number",
                                "minimum": 0
                            }
                        },
                        "additionalProperties": true,
                        "required": [
                            "nombre",
                            "incluido"
                        ]
                    },
                    "minItems": 1
                },
                "ultimas_resenias": {
                    "bsonType": "array",
                    "additionalItems": true,
                    "items": {
                        "bsonType": "object",
                        "properties": {
                            "autor": {
                                "bsonType": "string"
                            },
                            "calificacion": {
                                "bsonType": "int",
                                "maximum": 5,
                                "minimum": 1
                            },
                            "comentario": {
                                "bsonType": "string"
                            }
                        },
                        "additionalProperties": true,
                        "required": [
                            "autor",
                            "calificacion",
                            "comentario"
                        ]
                    },
                    "maxItems": 3
                }
            },
            "additionalProperties": true,
            "required": [
                "id_habitacion_sql",
                "distrito",
                "universidad_cercana",
                "precio_mensual",
                "bano_propio",
                "estado",
                "propietario",
                "reglas",
                "servicios"
            ]
        }
    },
    "validationLevel": "strict",
    "validationAction": "error"
});

db.publicaciones.createIndex({
    "id_habitacion_sql": 1
},
{
    "name": "idx_habitacion_sql_unique",
    "unique": true
});

db.publicaciones.createIndex({
    "distrito": 1,
    "precio_mensual": 1,
    "estado": 1
},
{
    "name": "idx_distrito_precio_estado"
});




db.createCollection("resenias", {
    "capped": false,
    "validator": {
        "$jsonSchema": {
            "bsonType": "object",
            "title": "resenias",
            "properties": {
                "_id": {
                    "bsonType": "objectId"
                },
                "id_contrato_sql": {
                    "bsonType": "int",
                    "minimum": 1
                },
                "id_habitacion_sql": {
                    "bsonType": "int",
                    "minimum": 1
                },
                "tipo_resenia": {
                    "bsonType": "string",
                    "enum": [
                        "Sobre la habitación",
                        "Sobre el propietario",
                        "Sobre el estudiante"
                    ]
                },
                "autor": {
                    "bsonType": "object",
                    "properties": {
                        "nombre": {
                            "bsonType": "string"
                        },
                        "rol": {
                            "bsonType": "string",
                            "enum": [
                                "estudiante",
                                "propietario"
                            ]
                        },
                        "universidad": {
                            "bsonType": "string"
                        }
                    },
                    "additionalProperties": false,
                    "required": [
                        "nombre",
                        "rol"
                    ]
                },
                "calificacion": {
                    "bsonType": "int",
                    "maximum": 5,
                    "minimum": 1
                },
                "comentario": {
                    "bsonType": "string",
                    "minLength": 5
                },
                "etiquetas": {
                    "bsonType": "array",
                    "additionalItems": true,
                    "items": {
                        "bsonType": "string"
                    }
                },
                "respuesta": {
                    "bsonType": [
                        "object",
                        "null"
                    ],
                    "properties": {
                        "mensaje": {
                            "bsonType": "string"
                        },
                        "fecha": {
                            "bsonType": "date"
                        }
                    },
                    "additionalProperties": true,
                    "required": [
                        "mensaje",
                        "fecha"
                    ]
                },
                "fecha": {
                    "bsonType": "date"
                },
                "habitacion": {
                    "bsonType": "object",
                    "properties": {
                        "distrito": {
                            "bsonType": "string"
                        },
                        "direccion": {
                            "bsonType": "string"
                        },
                        "tipo": {
                            "bsonType": "string",
                            "enum": [
                                "Individual",
                                "Compartida"
                            ]
                        },
                        "propietario": {
                            "bsonType": "string"
                        }
                    },
                    "additionalProperties": false,
                    "required": [
                        "distrito",
                        "propietario"
                    ]
                }
            },
            "additionalProperties": true,
            "required": [
                "id_contrato_sql",
                "id_habitacion_sql",
                "tipo_resenia",
                "autor",
                "calificacion",
                "comentario",
                "fecha",
                "habitacion"
            ]
        }
    },
    "validationLevel": "strict",
    "validationAction": "error"
});

db.resenias.createIndex({
    "habitacion.propietario": 1
},
{
    "name": "idx_habitacion_propietario"
});

db.resenias.createIndex({
    "id_contrato_sql": 1,
    "tipo_resenia": 1
},
{
    "name": "idx_contrato_tipo_unique",
    "unique": true
});
