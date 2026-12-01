# ustay-bd-tf1
Grupo 4 - Base de Datos (7938)
UStay — Plataforma de Alojamiento Universitario

![Curso](https://img.shields.io/badge/UPC-1ASI0787%20Base%20de%20Datos-red)
![SQL Server](https://img.shields.io/badge/SQL%20Server-Relacional-blue)
![MongoDB](https://img.shields.io/badge/MongoDB-NoSQL-green)
![Estado](https://img.shields.io/badge/Entrega-TF1%20Completado-brightgreen)

**UStay** es una plataforma digital que conecta a estudiantes universitarios en Lima Metropolitana con propietarios verificados que ofrecen habitaciones en alquiler. El sistema implementa una **arquitectura híbrida**: **SQL Server** garantiza la integridad transaccional (contratos, pagos y auditoría), mientras que **MongoDB** optimiza las búsquedas rápidas de habitaciones y reseñas mediante documentos flexibles.

---

## 👥 Equipo — Startup Loomi (Grupo 4 · Sección 7938)

| Integrante | Rol / Aporte Principal |
| :--- | :--- |
| **Lescano Luna, Jharinara Stefany** | Registro transaccional de solicitudes, pagos y análisis de reseñas positivas |
| **Primo Osorio, Leonardo** | Aprobación de contratos, reporte de puntualidad (Cursor/IF-ELSE) y control de reseñas |
| **Rojas Tomas, Leonard Paul** | Historial de cumplimiento, reporte de ingresos y análisis de reputación sin respuesta |
| **Solis Collachagua, Brayan Sebastian** | Trigger histórico de precios, función de costo real y estadísticas por distrito |
| **Sotelo Armas, Diana Alejandra** | Modelado NoSQL (Hackolade), búsqueda parametrizada y vista consolidada |

---

## 📂 Artefactos del Repositorio

### 1. Base de Datos Relacional (SQL Server)
* `UStayModeloFisicoSQL.erd` / `UStayModeloFisico.png` — Diagrama entidad-relación físico (`UStayDB`).
* `creacion_carga_ustay_sqlserver.sql` — DDL de las 20 tablas + tabla auxiliar de historial de precios y carga de datos.
* `consultas_ustay_sqlserver.sql` — 15 objetos T-SQL (procedimientos con `HAVING`, subqueries, `CURSOR`, `IF-ELSE`, `TRY-CATCH`, triggers, función escalar y vista).

### 2. Base de Datos No Relacional (MongoDB)
* `ustay_nosql.json` / `UStay Model diagram - Model.png` — Modelo documental y diagrama ER en Hackolade.
* `creacion_ustay_mongodb.js` — Esquema `$jsonSchema` en modo `strict` e índices de `publicaciones` y `resenias`.
* `carga_ustay_mongodb.mongodb.js` — Creación de colecciones, índices y carga inicial de documentos (`ustay_nosql`).
* `consultas_ustay_mongodb.mongodb.js` — 10 consultas y agregaciones (`aggregate`, `$match`, `$group`, `$project`, `$sort`, `updateOne`).

---

## 🚀 Guía Rápida de Ejecución

1. **SQL Server:** Ejecutar `creacion_carga_ustay_sqlserver.sql`, luego ejecutar una sola vez la **Parte 1** de `consultas_ustay_sqlserver.sql` y probar individualmente las consultas de la **Parte 2** (dejando `L1` al final).
2. **MongoDB:** Ejecutar `carga_ustay_mongodb.mongodb.js` en `mongosh` o MongoDB Compass y luego ejecutar las consultas de `consultas_ustay_mongodb.mongodb.js`.
