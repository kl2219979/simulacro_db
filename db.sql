-- =============================================================================
-- db.sql — Definición del esquema (DDL)
-- Proyecto: simulacro_db | Motor: PostgreSQL 17
-- =============================================================================
--
-- Propósito:
--   Crear las 11 tablas del modelo relacional de RiwiSupply.
--
-- Requisitos previos:
--   - PostgreSQL en ejecución (ver docker-compose.yml)
--   - Base de datos simulacro_db creada (automática con Docker)
--
-- Ejecución:
--   psql -h localhost -p 5488 -U admin -d simulacro_db -f db.sql
--
-- Orden de creación (respeta dependencias de claves foráneas):
--   paises → ciudades → categorias → subcategorias → unidades_medida
--   → productos → bodegas → proveedores → compras → detalle_compra
--   → movimientos_inventario
--
-- Convenciones:
--   SERIAL       = entero autoincremental (PostgreSQL)
--   PRIMARY KEY  = identificador único de fila
--   FOREIGN KEY  = referencia a otra tabla
--   ON DELETE RESTRICT = impide borrar un registro padre si tiene hijos
-- =============================================================================


-- -----------------------------------------------------------------------------
-- paises — Catálogo de países
-- Columnas: id, nombre
-- Relaciones: ciudades.pais_id → paises.id
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS paises (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE NOT NULL
);


-- -----------------------------------------------------------------------------
-- ciudades — Ciudades asociadas a un país
-- Columnas: id, nombre, pais_id (FK)
-- Relaciones: bodegas.ciudad_id, proveedores.ciudad_id → ciudades.id
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ciudades (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE NOT NULL,
    pais_id INT NOT NULL,
    FOREIGN KEY (pais_id) REFERENCES paises(id) ON DELETE RESTRICT
);


-- -----------------------------------------------------------------------------
-- categorias — Clasificación general de productos (Eléctrico, Plomería, etc.)
-- Columnas: id, nombre
-- Relaciones: subcategorias.categoria_id → categorias.id
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS categorias (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE NOT NULL
);


-- -----------------------------------------------------------------------------
-- subcategorias — Subdivisión de categorías (Tornillos, Válvulas, etc.)
-- Columnas: id, nombre, categoria_id (FK)
-- Relaciones: productos.subcategoria_id → subcategorias.id
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS subcategorias (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE NOT NULL,
    categoria_id INT NOT NULL,
    FOREIGN KEY (categoria_id) REFERENCES categorias(id) ON DELETE RESTRICT
);


-- -----------------------------------------------------------------------------
-- unidades_medida — Unidades del catálogo (bto, gal, m, und, etc.)
-- Columnas: id, nombre, abreviatura
-- Relaciones: productos.unidad_medida_id → unidades_medida.id
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS unidades_medida (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(50) UNIQUE NOT NULL,
    abreviatura VARCHAR(10) UNIQUE NOT NULL
);


-- -----------------------------------------------------------------------------
-- productos — Catálogo de productos
-- Columnas: id, nombre, descripcion, subcategoria_id (FK), unidad_medida_id (FK)
-- Relaciones: detalle_compra.producto_id → productos.id
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS productos (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(255),
    subcategoria_id INT NOT NULL,
    unidad_medida_id INT NOT NULL,
    FOREIGN KEY (subcategoria_id) REFERENCES subcategorias(id) ON DELETE RESTRICT,
    FOREIGN KEY (unidad_medida_id) REFERENCES unidades_medida(id) ON DELETE RESTRICT
);


-- -----------------------------------------------------------------------------
-- bodegas — Almacenes físicos con responsable y ubicación
-- Columnas: id, nombre, direccion, responsable, ciudad_id (FK)
-- Relaciones: movimientos_inventario.bodega_id → bodegas.id
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bodegas (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(200) NOT NULL,
    responsable VARCHAR(100) NOT NULL,
    ciudad_id INT NOT NULL,
    FOREIGN KEY (ciudad_id) REFERENCES ciudades(id) ON DELETE RESTRICT
);


-- -----------------------------------------------------------------------------
-- proveedores — Empresas proveedoras
-- Columnas: id, nombre, nit, telefono, email, ciudad_id (FK)
-- Relaciones: compras.proveedor_id → proveedores.id
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS proveedores (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    nit VARCHAR(20) UNIQUE NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    ciudad_id INT NOT NULL,
    FOREIGN KEY (ciudad_id) REFERENCES ciudades(id) ON DELETE RESTRICT
);


-- -----------------------------------------------------------------------------
-- compras — Cabecera de cada compra a un proveedor
-- Columnas: id, fecha, proveedor_id (FK), valor_total, observaciones
-- Relaciones: detalle_compra.compra_id → compras.id
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS compras (
    id SERIAL PRIMARY KEY,
    fecha DATE DEFAULT CURRENT_DATE,
    proveedor_id INT NOT NULL,
    valor_total DECIMAL(10, 2) NOT NULL CHECK (valor_total > 0),
    observaciones TEXT,
    FOREIGN KEY (proveedor_id) REFERENCES proveedores(id) ON DELETE RESTRICT
);


-- -----------------------------------------------------------------------------
-- detalle_compra — Líneas de producto por compra
-- Columnas: id, compra_id (FK), producto_id (FK), cantidad,
--           precio_unitario, subtotal
-- Relaciones: movimientos_inventario.detalle_compra_id → detalle_compra.id
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS detalle_compra (
    id SERIAL PRIMARY KEY,
    compra_id INT NOT NULL,
    producto_id INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10, 2) NOT NULL CHECK (precio_unitario > 0),
    subtotal DECIMAL(10, 2) NOT NULL CHECK (subtotal > 0),
    FOREIGN KEY (compra_id) REFERENCES compras(id) ON DELETE RESTRICT,
    FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE RESTRICT
);


-- -----------------------------------------------------------------------------
-- movimientos_inventario — Ingresos y egresos de stock por bodega
-- Columnas: id, detalle_compra_id (FK), bodega_id (FK), tipo, cantidad,
--           stock_actual
-- tipo: 'ingreso' (entrada) | 'egreso' (salida)
-- Nota: el Excel usa Entrada/Salida; insert.sql las mapea a ingreso/egreso
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS movimientos_inventario (
    id SERIAL PRIMARY KEY,
    detalle_compra_id INT NOT NULL ,
    bodega_id INT NOT NULL,
    tipo TEXT NOT NULL CHECK (tipo IN ('ingreso', 'egreso')),
    cantidad INT NOT NULL CHECK (cantidad > 0),
    stock_actual INT NOT NULL CHECK (stock_actual >= 0),
    FOREIGN KEY (bodega_id) REFERENCES bodegas(id) ON DELETE RESTRICT,
    FOREIGN KEY (detalle_compra_id) REFERENCES detalle_compra(id) ON DELETE RESTRICT
);
