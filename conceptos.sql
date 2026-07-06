-- =============================================================================
-- conceptos.sql — Tipos de comandos SQL
-- Proyecto: simulacro_db | Motor: PostgreSQL 17
-- =============================================================================
--
-- Propósito:
--   Explicar de forma didáctica las categorías en que se agrupan los comandos SQL.
--   Este archivo es de LECTURA y referencia; no es obligatorio ejecutarlo completo.
--
-- Las 5 categorías principales:
--
--   DQL  → Data Query Language      (consultar datos)
--   DML  → Data Manipulation Language (insertar, modificar, borrar datos)
--   DDL  → Data Definition Language   (crear y modificar estructura)
--   DCL  → Data Control Language      (permisos y seguridad)
--   TCL  → Transaction Control Language (transacciones)
--
-- Analogía con una biblioteca:
--   DDL  = construir estanterías y catalogar secciones
--   DML  = agregar, corregir o retirar libros de las estanterías
--   DQL  = buscar y leer libros
--   DCL  = decidir quién puede entrar y qué puede hacer
--   TCL  = confirmar o cancelar un lote de cambios antes de que queden fijos
--
-- Archivos del proyecto por categoría:
--   DDL  → db.sql
--   DML  → insert.sql
--   DQL  → consultas.sql (niveles 1–10)
--   TCL  → consultas.sql (nivel 12)
--   DDL  → consultas.sql (niveles 11 vistas, 13 ALTER, 14 INDEX)
--   DCL  → (no incluido; ver sección DCL más abajo)
-- =============================================================================


-- #############################################################################
-- DQL — DATA QUERY LANGUAGE (Lenguaje de consulta de datos)
-- #############################################################################
--
-- ¿Qué hace?
--   Permite LEER información de la base de datos sin modificarla.
--   Es la categoría más usada en el día a día (reportes, análisis, listados).
--
-- Comando principal:
--   SELECT
--
-- Cláusulas habituales (todas opcionales excepto SELECT y FROM):
--   SELECT   → columnas a mostrar
--   FROM     → tabla(s) origen
--   WHERE    → filtrar filas
--   GROUP BY → agrupar para totales
--   HAVING   → filtrar grupos
--   ORDER BY → ordenar
--   LIMIT    → limitar cantidad de filas
--
-- Característica:
--   No cambia datos ni estructura. Es seguro ejecutar SELECT en producción
--   (salvo que la consulta sea muy pesada y afecte rendimiento).
--
-- Ejemplos con simulacro_db:
-- -----------------------------------------------------------------------------

-- Listar todas las ciudades
SELECT id, nombre FROM ciudades;

-- Filtrar compras mayores a 2 millones
SELECT id, fecha, valor_total
FROM compras
WHERE valor_total > 2000000;

-- Unir proveedores con su ciudad (JOIN)
SELECT p.nombre AS proveedor, c.nombre AS ciudad
FROM proveedores p
INNER JOIN ciudades c ON c.id = p.ciudad_id;

-- Contar compras por proveedor (agregación)
SELECT proveedor_id, COUNT(*) AS total
FROM compras
GROUP BY proveedor_id;

-- Más ejemplos: ver consultas.sql niveles 1 a 10


-- #############################################################################
-- DML — DATA MANIPULATION LANGUAGE (Lenguaje de manipulación de datos)
-- #############################################################################
--
-- ¿Qué hace?
--   Modifica el CONTENIDO de las tablas (las filas), no su estructura.
--   Trabaja con los datos que ya existen dentro de tablas creadas con DDL.
--
-- Comandos principales:
--   INSERT  → agregar filas nuevas
--   UPDATE  → modificar filas existentes
--   DELETE  → eliminar filas
--
-- Nota sobre SELECT:
--   Algunos libros clasifican SELECT dentro del DML. Otros lo separan como DQL.
--   En este proyecto usamos DQL para SELECT y DML para INSERT/UPDATE/DELETE.
--
-- Ejemplos con simulacro_db:
-- -----------------------------------------------------------------------------

-- INSERT: agregar un país (dato nuevo)
-- INSERT INTO paises (nombre) VALUES ('Ecuador');

-- INSERT múltiple: varias filas en un solo comando
-- INSERT INTO categorias (nombre) VALUES
--     ('Herramientas'),
--     ('Seguridad industrial');

-- UPDATE: cambiar observaciones de una compra
-- UPDATE compras
-- SET observaciones = 'Pedido revisado'
-- WHERE id = 1;

-- DELETE: borrar una fila específica (cuidado con las FK)
-- DELETE FROM compras WHERE id = 999;

-- Archivo del proyecto con DML masivo: insert.sql
--   Carga paises, ciudades, productos, compras, etc. desde el Excel.


-- #############################################################################
-- DDL — DATA DEFINITION LANGUAGE (Lenguaje de definición de datos)
-- #############################################################################
--
-- ¿Qué hace?
--   Define, modifica o elimina la ESTRUCTURA de la base de datos:
--   tablas, columnas, índices, vistas, constraints.
--   No trabaja con filas de negocio directamente; define el "molde".
--
-- Comandos principales:
--   CREATE   → crear objetos (TABLE, INDEX, VIEW, DATABASE...)
--   ALTER    → modificar objetos existentes
--   DROP     → eliminar objetos
--   TRUNCATE → vaciar una tabla (borra filas, mantiene estructura)
--   RENAME   → renombrar tablas o columnas (en PostgreSQL vía ALTER)
--
-- Característica:
--   Los cambios DDL suelen ser permanentes. En PostgreSQL muchos DDL
--   pueden ejecutarse dentro de una transacción y deshacerse con ROLLBACK.
--
-- Ejemplos con simulacro_db:
-- -----------------------------------------------------------------------------

-- CREATE TABLE: definir estructura (extracto de db.sql)
-- CREATE TABLE proveedores (
--     id SERIAL PRIMARY KEY,
--     nombre VARCHAR(100) NOT NULL,
--     nit VARCHAR(20) UNIQUE NOT NULL,
--     ciudad_id INT NOT NULL,
--     FOREIGN KEY (ciudad_id) REFERENCES ciudades(id)
-- );

-- ALTER: agregar columna a una tabla existente
-- ALTER TABLE proveedores ADD COLUMN sitio_web VARCHAR(200);

-- CREATE INDEX: acelerar consultas (también es DDL)
-- CREATE INDEX idx_compras_proveedor ON compras (proveedor_id);

-- CREATE VIEW: vista guardada (DDL que define un objeto consultable)
-- CREATE VIEW v_proveedores_ciudad AS
-- SELECT p.nombre, c.nombre AS ciudad
-- FROM proveedores p JOIN ciudades c ON c.id = p.ciudad_id;

-- DROP: eliminar tabla (¡destructivo!)
-- DROP TABLE IF EXISTS audit_log;

-- TRUNCATE: vaciar tabla sin borrarla
-- TRUNCATE TABLE movimientos_inventario RESTART IDENTITY;

-- Archivos del proyecto:
--   db.sql        → CREATE TABLE de las 11 tablas
--   consultas.sql → ALTER (nivel 13), INDEX (nivel 14), VIEW (nivel 11)


-- #############################################################################
-- DCL — DATA CONTROL LANGUAGE (Lenguaje de control de datos)
-- #############################################################################
--
-- ¿Qué hace?
--   Controla PERMISOS: quién puede leer, escribir o administrar objetos.
--   Es fundamental en entornos con varios usuarios (producción, equipos).
--
-- Comandos principales:
--   GRANT  → otorgar permisos
--   REVOKE → quitar permisos
--
-- Permisos comunes en PostgreSQL:
--   SELECT       → consultar (DQL)
--   INSERT       → insertar (DML)
--   UPDATE       → modificar (DML)
--   DELETE       → borrar (DML)
--   ALL          → todos los anteriores
--   CREATE       → crear objetos en un esquema
--   USAGE        → usar un esquema
--
-- Ejemplos (requieren rol superusuario o dueño del objeto):
-- -----------------------------------------------------------------------------

-- Crear un usuario de solo lectura para reportes
-- CREATE ROLE lector_reportes WITH LOGIN PASSWORD 'clave_segura';

-- Permitir conectarse a la base de datos
-- GRANT CONNECT ON DATABASE simulacro_db TO lector_reportes;

-- Permitir usar el esquema public
-- GRANT USAGE ON SCHEMA public TO lector_reportes;

-- Solo puede hacer SELECT en compras y proveedores
-- GRANT SELECT ON compras, proveedores TO lector_reportes;

-- Usuario de aplicación con lectura y escritura en tablas de negocio
-- CREATE ROLE app_riwisupply WITH LOGIN PASSWORD 'clave_segura';
-- GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO app_riwisupply;

-- Quitar permiso de DELETE
-- REVOKE DELETE ON compras FROM app_riwisupply;

-- En simulacro_db local (Docker) usas el usuario admin con todos los permisos.
-- DCL se aplica en despliegues reales con varios roles.


-- #############################################################################
-- TCL — TRANSACTION CONTROL LANGUAGE (Lenguaje de control de transacciones)
-- #############################################################################
--
-- ¿Qué hace?
--   Agrupa varios comandos DML (y a veces DDL) en una UNIDAD ATÓMICA:
--   o se aplican todos los cambios, o ninguno.
--   Garantiza consistencia cuando una operación tiene varios pasos.
--
-- Comandos principales:
--   BEGIN (o START TRANSACTION)  → iniciar transacción
--   COMMIT                         → confirmar cambios (permanentes)
--   ROLLBACK                       → deshacer todo desde el BEGIN
--   SAVEPOINT nombre               → punto de control intermedio
--   ROLLBACK TO SAVEPOINT nombre   → deshacer solo hasta ese punto
--   RELEASE SAVEPOINT nombre       → eliminar un savepoint
--
-- Propiedades ACID de una transacción:
--   Atomicity   → todo o nada
--   Consistency → la BD pasa de un estado válido a otro válido
--   Isolation   → transacciones concurrentes no se pisan entre sí
--   Durability  → tras COMMIT, los datos persisten aunque falle el sistema
--
-- Ejemplos con simulacro_db:
-- -----------------------------------------------------------------------------

-- Ejemplo: registrar compra + detalle (todo o nada)
-- BEGIN;
--
-- INSERT INTO compras (fecha, proveedor_id, valor_total)
-- VALUES ('2024-12-20', 1, 500000);
--
-- INSERT INTO detalle_compra (compra_id, producto_id, cantidad, precio_unitario, subtotal)
-- VALUES (
--     currval(pg_get_serial_sequence('compras', 'id')),
--     1, 100, 1250, 125000
-- );
--
-- COMMIT;    -- confirma ambos INSERT
-- ROLLBACK;  -- deshacería ambos si algo falló

-- Ejemplo: savepoint para revertir solo un paso
-- BEGIN;
-- UPDATE compras SET observaciones = 'Paso 1' WHERE id = 1;
-- SAVEPOINT sp1;
-- UPDATE compras SET observaciones = 'Paso 2' WHERE id = 2;
-- ROLLBACK TO SAVEPOINT sp1;  -- deshace solo el UPDATE de id=2
-- COMMIT;

-- insert.sql usa TCL al inicio y final:
--   BEGIN;  ... todos los INSERT ...  COMMIT;

-- Más ejemplos: consultas.sql nivel 12


-- #############################################################################
-- RESUMEN COMPARATIVO
-- #############################################################################
--
--  Categoría | Pregunta que responde          | ¿Modifica datos? | ¿Modifica estructura?
--  ----------|--------------------------------|------------------|----------------------
--  DQL       | ¿Qué hay en la base?           | No               | No
--  DML       | ¿Cómo cambio los datos?        | Sí               | No
--  DDL       | ¿Cómo cambio tablas/índices?   | Puede (TRUNCATE) | Sí
--  DCL       | ¿Quién puede hacer qué?        | No               | No
--  TCL       | ¿Confirmo o deshago cambios?   | Indirectamente   | Indirectamente
--
--  Orden típico al montar un proyecto:
--    1. DDL  → crear tablas (db.sql)
--    2. DML  → cargar datos (insert.sql)
--    3. DCL  → definir usuarios y permisos (en producción)
--    4. DQL  → consultar y analizar (consultas.sql)
--    5. TCL  → envolver operaciones críticas en transacciones
--
--  Un mismo script puede mezclar categorías. Ejemplo insert.sql:
--    TCL (BEGIN/COMMIT) + DML (INSERT)


-- #############################################################################
-- MAPA RÁPIDO: COMANDO → CATEGORÍA
-- #############################################################################
--
--  DQL  : SELECT
--
--  DML  : INSERT, UPDATE, DELETE
--
--  DDL  : CREATE, ALTER, DROP, TRUNCATE, COMMENT ON
--         CREATE TABLE, CREATE INDEX, CREATE VIEW, CREATE DATABASE
--
--  DCL  : GRANT, REVOKE, CREATE USER/ROLE
--
--  TCL  : BEGIN, COMMIT, ROLLBACK, SAVEPOINT


-- =============================================================================
-- FIN — conceptos.sql
-- Para practicar cada categoría en detalle, ver:
--   db.sql         → DDL
--   insert.sql     → DML + TCL
--   consultas.sql  → DQL, TCL, DDL (ALTER, VIEW, INDEX)
--   DCL.sql        → GRANT, REVOKE, roles (práctica)
-- =============================================================================
