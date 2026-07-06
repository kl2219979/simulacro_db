-- =============================================================================
-- DCL.sql — Data Control Language (Control de permisos)
-- Proyecto: simulacro_db | Motor: PostgreSQL 17
-- =============================================================================
--
-- Propósito:
--   Aprender a crear usuarios/roles y otorgar o revocar permisos con GRANT y REVOKE.
--
-- Requisitos:
--   - Ejecutar como usuario con privilegios suficientes (admin en Docker)
--   - db.sql e insert.sql ya ejecutados
--   - Conexión: psql -h localhost -p 5488 -U admin -d simulacro_db
--
-- Comandos DCL principales:
--   CREATE ROLE / CREATE USER  → crear identidades de acceso
--   GRANT                      → otorgar permisos
--   REVOKE                     → quitar permisos
--   ALTER ROLE                 → modificar atributos del rol
--   DROP ROLE                  → eliminar rol
--
-- IMPORTANTE:
--   Este script CREA roles en tu base de datos local.
--   Al final (sección 8) hay comandos para limpiar los roles de práctica.
--   Ejecuta sección por sección, no todo el archivo de una vez.
--
-- Relacionado: conceptos.sql (teoría DCL)
-- =============================================================================


-- #############################################################################
-- 1. CONCEPTOS BÁSICOS
-- #############################################################################
--
-- En PostgreSQL un USUARIO es un ROL con permiso de LOGIN.
--   CREATE USER nombre  ≡  CREATE ROLE nombre WITH LOGIN
--
-- Niveles donde se aplican permisos:
--   DATABASE  → conectarse a simulacro_db
--   SCHEMA    → usar el esquema public
--   TABLE     → SELECT, INSERT, UPDATE, DELETE sobre una tabla
--   SEQUENCE  → usar SERIAL (necesario para INSERT con id autogenerado)
--   COLUMN    → permiso sobre columnas específicas (poco común)
--
-- Principio de mínimo privilegio:
--   Dar solo los permisos necesarios para cada persona o aplicación.


-- #############################################################################
-- 2. VER ROLES Y PERMISOS ACTUALES
-- #############################################################################

-- Listar roles del servidor
SELECT rolname AS rol, rolcanlogin AS puede_conectar
FROM pg_roles
ORDER BY rolname;

-- En psql también:
--   \du              -- listar roles
--   \dp              -- permisos en tablas
--   \z compras       -- permisos de una tabla

-- Ver permisos de tablas en public
SELECT
    grantee   AS rol,
    table_name AS tabla,
    privilege_type AS permiso
FROM information_schema.table_privileges
WHERE table_schema = 'public'
ORDER BY table_name, grantee;


-- #############################################################################
-- 3. CREAR ROLES DE PRÁCTICA
-- #############################################################################
-- Tres perfiles típicos en un sistema como RiwiSupply:

-- 3.1 Lector de reportes: solo consultas (DQL)
CREATE ROLE lector_reportes
WITH LOGIN PASSWORD 'lector123';

-- 3.2 App de compras: leer y escribir datos de negocio (DML)
CREATE ROLE app_compras
WITH LOGIN PASSWORD 'app123';

-- 3.3 Auditor: leer todo el esquema public, sin modificar
CREATE ROLE auditor
WITH LOGIN PASSWORD 'auditor123';


-- #############################################################################
-- 4. GRANT — Otorgar permisos
-- #############################################################################

-- -----------------------------------------------------------------------------
-- 4.1 Permiso para conectarse a la base de datos
-- -----------------------------------------------------------------------------
-- Sin CONNECT el rol no puede abrir sesión en simulacro_db.

GRANT CONNECT ON DATABASE simulacro_db TO lector_reportes;
GRANT CONNECT ON DATABASE simulacro_db TO app_compras;
GRANT CONNECT ON DATABASE simulacro_db TO auditor;


-- -----------------------------------------------------------------------------
-- 4.2 Permiso para usar el esquema public
-- -----------------------------------------------------------------------------
-- Sin USAGE no puede ver ni acceder a las tablas del esquema.

GRANT USAGE ON SCHEMA public TO lector_reportes;
GRANT USAGE ON SCHEMA public TO app_compras;
GRANT USAGE ON SCHEMA public TO auditor;


-- -----------------------------------------------------------------------------
-- 4.3 Lector de reportes — Solo SELECT en tablas de consulta frecuente
-- -----------------------------------------------------------------------------

GRANT SELECT ON compras, proveedores, detalle_compra, productos
TO lector_reportes;

-- Probar (en otra sesión psql):
--   psql -h localhost -p 5488 -U lector_reportes -d simulacro_db
--   SELECT COUNT(*) FROM compras;        -- ✅ permitido
--   DELETE FROM compras WHERE id = 1;    -- ❌ denegado


-- -----------------------------------------------------------------------------
-- 4.4 App de compras — Lectura y escritura en tablas operativas
-- -----------------------------------------------------------------------------

GRANT SELECT, INSERT, UPDATE, DELETE
ON compras, detalle_compra, movimientos_inventario
TO app_compras;

-- Lectura en catálogos (sin modificar maestros)
GRANT SELECT ON productos, proveedores, bodegas
TO app_compras;

-- SERIAL usa secuencias; sin esto INSERT con id automático puede fallar
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO app_compras;


-- -----------------------------------------------------------------------------
-- 4.5 Auditor — Lectura en todas las tablas del esquema
-- -----------------------------------------------------------------------------

GRANT SELECT ON ALL TABLES IN SCHEMA public TO auditor;


-- -----------------------------------------------------------------------------
-- 4.6 GRANT con ALL PRIVILEGES (usar con cuidado)
-- -----------------------------------------------------------------------------
-- Otorga todos los permisos sobre el objeto. Solo para roles de confianza.

-- GRANT ALL PRIVILEGES ON compras TO app_compras;


-- -----------------------------------------------------------------------------
-- 4.7 Permisos por columna (granularidad fina)
-- -----------------------------------------------------------------------------
-- El lector puede ver proveedor y ciudad, pero no email ni teléfono.

GRANT SELECT (id, nombre, nit, ciudad_id) ON proveedores TO lector_reportes;

-- Si antes diste SELECT sobre toda la tabla, REVOKE primero la tabla completa
-- y luego concede solo las columnas deseadas.


-- #############################################################################
-- 5. REVOKE — Quitar permisos
-- #############################################################################
--
-- Sintaxis espejo de GRANT. Quita solo el permiso indicado.

-- Quitar DELETE a la app (no puede borrar compras, solo insertar/actualizar)
REVOKE DELETE ON compras FROM app_compras;

-- Quitar todo acceso a una tabla
-- REVOKE ALL ON TABLE proveedores FROM lector_reportes;

-- Verificar que DELETE fue revocado:
SELECT grantee, privilege_type
FROM information_schema.table_privileges
WHERE table_name = 'compras' AND grantee = 'app_compras';


-- #############################################################################
-- 6. ROLES EN CASCADA — Herencia de permisos
-- #############################################################################
--
-- Un rol puede ser miembro de otro rol y heredar sus permisos.

CREATE ROLE rol_base_lectura;

GRANT SELECT ON ciudades, paises, categorias TO rol_base_lectura;

-- lector_reportes hereda lo de rol_base_lectura más sus propios permisos
GRANT rol_base_lectura TO lector_reportes;


-- #############################################################################
-- 7. PERMISOS POR DEFECTO EN TABLAS FUTURAS
-- #############################################################################
--
-- ALTER DEFAULT PRIVILEGES aplica a tablas que cree el usuario actual
-- a partir de este momento (útil en despliegues reales).

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT ON TABLES TO auditor;


-- #############################################################################
-- 8. COMPROBAR PERMISOS CON FUNCIONES
-- #############################################################################

-- ¿lector_reportes puede hacer SELECT en compras?
SELECT has_table_privilege('lector_reportes', 'compras', 'SELECT');
-- true

-- ¿app_compras puede hacer DELETE en compras? (revocado en 5)
SELECT has_table_privilege('app_compras', 'compras', 'DELETE');
-- false

-- ¿app_compras puede INSERT?
SELECT has_table_privilege('app_compras', 'compras', 'INSERT');
-- true


-- #############################################################################
-- 9. ESCENARIOS DE PRÁCTICA
-- #############################################################################

-- Escenario A — Analista solo lectura de inventario
-- CREATE ROLE analista_inv WITH LOGIN PASSWORD 'inv123';
-- GRANT CONNECT ON DATABASE simulacro_db TO analista_inv;
-- GRANT USAGE ON SCHEMA public TO analista_inv;
-- GRANT SELECT ON movimientos_inventario, bodegas, productos, detalle_compra TO analista_inv;

-- Escenario B — Usuario que solo inserta compras (sin UPDATE ni DELETE)
-- CREATE ROLE cajero WITH LOGIN PASSWORD 'cajero123';
-- GRANT CONNECT ON DATABASE simulacro_db TO cajero;
-- GRANT USAGE ON SCHEMA public TO cajero;
-- GRANT SELECT ON productos, proveedores TO cajero;
-- GRANT INSERT ON compras, detalle_compra TO cajero;
-- GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO cajero;

-- Escenario C — Revocar acceso de emergencia
-- REVOKE CONNECT ON DATABASE simulacro_db FROM app_compras;


-- #############################################################################
-- 10. LIMPIEZA — Eliminar roles de práctica
-- #############################################################################
--
-- Ejecuta cuando termines de practicar para dejar la BD como antes.
-- Primero revoca membresías, luego elimina roles.

-- REVOKE rol_base_lectura FROM lector_reportes;
-- DROP ROLE IF EXISTS lector_reportes;
-- DROP ROLE IF EXISTS app_compras;
-- DROP ROLE IF EXISTS auditor;
-- DROP ROLE IF EXISTS rol_base_lectura;
-- DROP ROLE IF EXISTS analista_inv;
-- DROP ROLE IF EXISTS cajero;


-- =============================================================================
-- RESUMEN
-- =============================================================================
--
--  Paso típico al dar acceso a un usuario nuevo:
--    1. CREATE ROLE ... WITH LOGIN PASSWORD '...'
--    2. GRANT CONNECT ON DATABASE ...
--    3. GRANT USAGE ON SCHEMA public ...
--    4. GRANT SELECT / INSERT / UPDATE / DELETE ON tabla(s) ...
--    5. GRANT USAGE, SELECT ON SEQUENCES (si hará INSERT con SERIAL)
--    6. Probar conectándose con ese usuario
--
--  Para quitar acceso:
--    REVOKE permiso ON objeto FROM rol;
--    DROP ROLE nombre;
--
--  En desarrollo local (Docker) admin tiene control total.
--  En producción: contraseñas fuertes, mínimo privilegio, roles separados.
-- =============================================================================
