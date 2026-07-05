-- =============================================================================
-- insert.sql — Carga de datos (DML)
-- Proyecto: simulacro_db | Fuente: Dataset_RiwiSupply_SUCIO.xlsx
-- =============================================================================
--
-- Propósito:
--   Poblar las 11 tablas con los datos normalizados del Excel.
--
-- Requisitos previos:
--   1. Ejecutar db.sql (tablas creadas)
--   2. Tablas vacías (si repites la carga, trunca o recrea el esquema)
--
-- Ejecución:
--   psql -h localhost -p 5488 -U admin -d simulacro_db -f insert.sql
--
-- Orden de inserción (respeta claves foráneas):
--   paises → ciudades → categorias → subcategorias → unidades_medida
--   → bodegas → proveedores → productos → compras → detalle_compra
--   → movimientos_inventario
--
-- Transformaciones aplicadas al Excel:
--   - IDs secuenciales desde 1 en todas las tablas
--   - Productos: 101–108 del Excel renumerados a 1–8
--   - Movimientos: Entrada → ingreso | Salida → egreso
--   - Un INSERT por tabla (bulk con múltiples VALUES)
--
-- Al final se ejecuta setval() para sincronizar las secuencias SERIAL
-- con los IDs insertados manualmente.
-- =============================================================================

BEGIN;

-- paises
INSERT INTO paises (id, nombre) VALUES
    (1, 'Colombia');

-- ciudades
INSERT INTO ciudades (id, nombre, pais_id) VALUES
    (1, 'Bogotá D.C.', 1),
    (2, 'Barranquilla', 1),
    (3, 'Bucaramanga', 1),
    (4, 'Cali', 1),
    (5, 'Medellín', 1);

-- categorias
INSERT INTO categorias (id, nombre) VALUES
    (1, 'Aluminio'),
    (2, 'Construcción'),
    (3, 'Eléctrico'),
    (4, 'Electrónica'),
    (5, 'Ferretería'),
    (6, 'Materiales'),
    (7, 'Metales'),
    (8, 'Pinturas'),
    (9, 'Plásticos'),
    (10, 'Plomería');

-- subcategorias
INSERT INTO subcategorias (id, nombre, categoria_id) VALUES
    (1, 'Acabados', 8),
    (2, 'Aglomerantes', 2),
    (3, 'Cables', 3),
    (4, 'Interruptores', 3),
    (5, 'Perfiles', 1),
    (6, 'Tornillos', 5),
    (7, 'Tuberías', 9),
    (8, 'Válvulas', 10);

-- unidades_medida
INSERT INTO unidades_medida (id, nombre, abreviatura) VALUES
    (1, 'Bulto', 'bto'),
    (2, 'Galón', 'gal'),
    (3, 'Metro', 'm'),
    (4, 'Bolsa', 'bls'),
    (5, 'Unidad', 'und'),
    (6, 'Saco', 'sco');

-- bodegas
INSERT INTO bodegas (id, nombre, direccion, responsable, ciudad_id) VALUES
    (1, 'Bodega Central', 'Carrera 30 # 15-40', 'Carlos Rodríguez', 1),
    (2, 'Bodega Norte Barranquilla', 'Calle 80 # 43-20', 'María Pérez', 2),
    (3, 'Bodega Sur Cali', 'Av. Las Américas # 5-30', 'Andrés Gómez', 4),
    (4, 'Bodega Medellín', 'Carrera 50 # 45-67', 'Luisa Martínez', 5);

-- proveedores
INSERT INTO proveedores (id, nombre, nit, telefono, email, ciudad_id) VALUES
    (1, 'Ferretería Torres S.A.S.', '900123456-1', '3101234567', 'ferreteria.torres@gmail.com', 1),
    (2, 'Distribuidora Electrónica Medellín', '800987654-2', '3209876543', 'dist_electronica@gmail.com', 5),
    (3, 'Plastiflex Cali Ltda', '860456789-3', '3154567890', 'plastiflex@cali.com', 4),
    (4, 'Suministros Industriales del Norte', '901234567-4', '3057891234', 'suministros.norte@empresa.co', 2),
    (5, 'Tecno Partes Ltda.', '700345678-5', '6014567890', 'tecnopartes@empresa.com', 1),
    (6, 'Metales y Aleaciones S.A.', '890654321-6', '3168765432', 'm.aleaciones@yahoo.com', 3);

-- productos (101-108 renumerados a 1-8)
INSERT INTO productos (id, nombre, descripcion, subcategoria_id, unidad_medida_id) VALUES
    (1, 'Tornillo hexagonal 1/2 pulgada', 'Tornillo metálico para uso estructural', 6, 5),
    (2, 'Cable UTP Cat6', 'Cable de red categoría 6 para datos', 3, 3),
    (3, 'Tubo PVC 4 pulg.', 'Tubo de PVC sanitario diámetro 4 pulgadas', 7, 3),
    (4, 'Válvula paso 1/2"', 'Válvula de paso en bronce 1/2"', 8, 5),
    (5, 'Pintura base agua blanca 1GL', 'Pintura de caucho base agua color blanco', 1, 2),
    (6, 'Perfil de aluminio 1"x1"', 'Perfil de aluminio cuadrado 1 pulgada', 5, 3),
    (7, 'Interruptor simple', 'Interruptor eléctrico sencillo 110V', 4, 5),
    (8, 'Cemento gris 50kg', 'Cemento portland tipo I 50 kilos', 2, 1);

-- compras
INSERT INTO compras (id, fecha, proveedor_id, valor_total, observaciones) VALUES
    (1, '2023-07-12', 5, 1564000, NULL),
    (2, '2023-08-25', 4, 990000, 'Compra ordinaria'),
    (3, '2023-10-04', 1, 1156000, NULL),
    (4, '2024-04-27', 2, 720900, 'Pedido urgente'),
    (5, '2024-06-07', 6, 814000, NULL),
    (6, '2024-06-17', 5, 4968000, 'N/A'),
    (7, '2023-06-16', 2, 1308300, 'Compra ordinaria'),
    (8, '2023-07-18', 4, 1174800, NULL),
    (9, '2023-03-03', 1, 2016000, 'Reposición de stock'),
    (10, '2024-11-04', 4, 3857000, 'Ninguna'),
    (11, '2024-04-07', 4, 30000, NULL),
    (12, '2024-08-24', 2, 6638500, 'Pedido urgente'),
    (13, '2023-12-12', 5, 1665000, 'OK'),
    (14, '2023-11-28', 5, 1440000, 'Compra ordinaria'),
    (15, '2023-11-10', 2, 884000, 'Compra ordinaria'),
    (16, '2023-05-18', 5, 999000, 'Revisar calidad'),
    (17, '2023-09-17', 4, 4620000, NULL),
    (18, '2024-05-06', 1, 6825000, 'N/A'),
    (19, '2024-11-08', 3, 1434400, 'Pedido urgente'),
    (20, '2023-03-06', 3, 4305000, 'OK'),
    (21, '2024-05-31', 5, 799000, 'Compra ordinaria'),
    (22, NULL, 2, 1540000, 'Compra ordinaria'),
    (23, '2023-02-01', 5, 10800, 'N/A'),
    (24, '2023-05-24', 6, 5180000, 'Revisar calidad'),
    (25, '2023-04-02', 1, 124600, 'Ninguna'),
    (26, '2024-05-19', 3, 4732000, 'Compra ordinaria'),
    (27, '2024-04-30', 5, 4987500, 'Compra ordinaria'),
    (28, '2023-09-12', 4, 1420000, NULL),
    (29, '2023-04-28', 4, 1610900, 'Revisar calidad'),
    (30, '2024-06-20', 2, 596300, NULL),
    (31, '2024-12-02', 1, 1173000, 'Devolución parcial'),
    (32, '2024-10-16', 6, 328500, 'Sin observaciones'),
    (33, NULL, 2, 304850, 'Pedido urgente'),
    (34, '2023-02-28', 5, 1335000, 'OK'),
    (35, '2023-05-21', 5, 175500, 'OK'),
    (36, '2024-07-16', 1, 1953000, 'Pedido urgente'),
    (37, '2024-05-13', 2, 223200, 'Pedido urgente'),
    (38, '2024-10-05', 6, 2505000, 'Revisar calidad'),
    (39, '2024-06-03', 4, 3163500, 'Reposición de stock'),
    (40, '2023-03-23', 2, 1606500, 'Compra ordinaria'),
    (41, NULL, 5, 513000, 'N/A'),
    (42, '2023-07-18', 2, 1045500, 'OK'),
    (43, '2023-12-08', 5, 511500, 'Pedido urgente'),
    (44, NULL, 5, 696000, 'Pedido urgente'),
    (45, '2023-06-03', 4, 875600, 'Revisar calidad'),
    (46, '2023-11-14', 1, 357000, 'Compra ordinaria'),
    (47, '2023-03-30', 4, 4176000, 'Pedido urgente'),
    (48, '2024-10-28', 4, 73200, 'Pedido urgente'),
    (49, '2024-02-13', 5, 6790000, 'Ninguna'),
    (50, '2023-08-31', 6, 111600, 'Reposición de stock'),
    (51, '2024-02-14', 4, 1029000, 'OK'),
    (52, '2024-03-26', 5, 5915000, 'OK'),
    (53, '2024-01-10', 2, 168000, 'Pedido urgente'),
    (54, '2023-01-26', 6, 3397500, 'Revisar calidad'),
    (55, '2023-03-09', 5, 2765000, NULL),
    (56, '2023-12-03', 1, 374000, 'N/A'),
    (57, '2023-04-27', 5, 562500, NULL),
    (58, '2023-03-04', 1, 782000, 'Reposición de stock'),
    (59, '2023-05-02', 1, 301500, 'Pedido urgente'),
    (60, '2024-03-28', 2, 240000, 'N/A'),
    (61, '2024-04-08', 3, 3611000, NULL),
    (62, '2023-10-10', 1, 338800, 'N/A'),
    (63, '2023-09-11', 2, 165600, NULL),
    (64, '2024-12-01', 1, 672000, 'Reposición de stock'),
    (65, '2024-06-27', 1, 1503500, 'Reposición de stock'),
    (66, '2024-03-20', 2, 27300, 'OK'),
    (67, '2023-01-23', 1, 4165000, 'Compra ordinaria'),
    (68, '2023-06-20', 6, 308000, 'N/A'),
    (69, '2023-05-25', 2, 1121400, 'Pedido urgente'),
    (70, '2024-01-23', 6, 3366000, 'OK'),
    (71, '2024-01-15', 4, 814200, 'Ninguna'),
    (72, NULL, 2, 720000, NULL),
    (73, '2023-06-29', 3, 1650000, 'Devolución parcial'),
    (74, NULL, 4, 318500, 'Compra ordinaria'),
    (75, '2024-03-25', 6, 115700, 'Pedido urgente'),
    (76, '2023-08-28', 1, 1500000, 'Ninguna'),
    (77, '2023-05-05', 4, 1557500, 'OK'),
    (78, '2023-11-24', 5, 487600, 'Pedido urgente'),
    (79, '2023-11-07', 2, 4252500, 'OK'),
    (80, '2023-06-12', 6, 4080000, NULL);

-- detalle_compra
INSERT INTO detalle_compra (id, compra_id, producto_id, cantidad, precio_unitario, subtotal) VALUES
    (1, 1, 7, 184, 8500, 1564000),
    (2, 2, 4, 66, 15000, 990000),
    (3, 3, 7, 136, 8500, 1156000),
    (4, 4, 3, 81, 8900, 720900),
    (5, 5, 6, 37, 22000, 814000),
    (6, 6, 8, 184, 27000, 4968000),
    (7, 7, 3, 147, 8900, 1308300),
    (8, 8, 3, 132, 8900, 1174800),
    (9, 9, 8, 72, 28000, 2016000),
    (10, 10, 8, 133, 29000, 3857000),
    (11, 11, 1, 24, 1250, 30000),
    (12, 12, 5, 187, 35500, 6638500),
    (13, 13, 4, 111, 15000, 1665000),
    (14, 14, 6, 64, 22500, 1440000),
    (15, 15, 7, 104, 8500, 884000),
    (16, 16, 3, 111, 9000, 999000),
    (17, 17, 8, 165, 28000, 4620000),
    (18, 18, 5, 195, 35000, 6825000),
    (19, 19, 3, 163, 8800, 1434400),
    (20, 20, 5, 123, 35000, 4305000),
    (21, 21, 7, 94, 8500, 799000),
    (22, 22, 6, 70, 22000, 1540000),
    (23, 23, 1, 9, 1200, 10800),
    (24, 24, 5, 148, 35000, 5180000),
    (25, 25, 3, 14, 8900, 124600),
    (26, 26, 8, 169, 28000, 4732000),
    (27, 27, 8, 175, 28500, 4987500),
    (28, 28, 5, 40, 35500, 1420000),
    (29, 29, 3, 181, 8900, 1610900),
    (30, 30, 3, 67, 8900, 596300),
    (31, 31, 7, 138, 8500, 1173000),
    (32, 32, 2, 73, 4500, 328500),
    (33, 33, 2, 67, 4550, 304850),
    (34, 34, 4, 89, 15000, 1335000),
    (35, 35, 2, 39, 4500, 175500),
    (36, 36, 4, 126, 15500, 1953000),
    (37, 37, 1, 186, 1200, 223200),
    (38, 38, 4, 167, 15000, 2505000),
    (39, 39, 8, 111, 28500, 3163500),
    (40, 40, 7, 189, 8500, 1606500),
    (41, 41, 2, 114, 4500, 513000),
    (42, 42, 7, 123, 8500, 1045500),
    (43, 43, 4, 33, 15500, 511500),
    (44, 44, 7, 87, 8000, 696000),
    (45, 45, 2, 199, 4400, 875600),
    (46, 46, 6, 17, 21000, 357000),
    (47, 47, 5, 116, 36000, 4176000),
    (48, 48, 1, 61, 1200, 73200),
    (49, 49, 5, 194, 35000, 6790000),
    (50, 50, 1, 93, 1200, 111600),
    (51, 51, 6, 49, 21000, 1029000),
    (52, 52, 5, 169, 35000, 5915000),
    (53, 53, 6, 8, 21000, 168000),
    (54, 54, 6, 151, 22500, 3397500),
    (55, 55, 5, 79, 35000, 2765000),
    (56, 56, 7, 44, 8500, 374000),
    (57, 57, 2, 125, 4500, 562500),
    (58, 58, 6, 34, 23000, 782000),
    (59, 59, 2, 67, 4500, 301500),
    (60, 60, 4, 16, 15000, 240000),
    (61, 61, 6, 157, 23000, 3611000),
    (62, 62, 2, 77, 4400, 338800),
    (63, 63, 1, 144, 1150, 165600),
    (64, 64, 8, 24, 28000, 672000),
    (65, 65, 4, 97, 15500, 1503500),
    (66, 66, 1, 21, 1300, 27300),
    (67, 67, 5, 119, 35000, 4165000),
    (68, 68, 8, 11, 28000, 308000),
    (69, 69, 3, 126, 8900, 1121400),
    (70, 70, 6, 153, 22000, 3366000),
    (71, 71, 2, 177, 4600, 814200),
    (72, 72, 3, 80, 9000, 720000),
    (73, 73, 4, 110, 15000, 1650000),
    (74, 74, 2, 70, 4550, 318500),
    (75, 75, 3, 13, 8900, 115700),
    (76, 76, 4, 100, 15000, 1500000),
    (77, 77, 3, 175, 8900, 1557500),
    (78, 78, 2, 106, 4600, 487600),
    (79, 79, 6, 189, 22500, 4252500),
    (80, 80, 5, 120, 34000, 4080000);

-- movimientos_inventario
INSERT INTO movimientos_inventario (id, detalle_compra_id, bodega_id, tipo, cantidad, stock_actual) VALUES
    (1, 1, 2, 'ingreso', 170, 17),
    (2, 2, 2, 'ingreso', 39, 487),
    (3, 3, 2, 'egreso', 26, 18),
    (4, 4, 3, 'ingreso', 42, 124),
    (5, 5, 2, 'ingreso', 17, 361),
    (6, 6, 1, 'ingreso', 138, 36),
    (7, 7, 3, 'ingreso', 85, 432),
    (8, 8, 4, 'egreso', 129, 353),
    (9, 9, 2, 'ingreso', 59, 95),
    (10, 10, 3, 'egreso', 61, 492),
    (11, 11, 1, 'egreso', 19, 299),
    (12, 12, 1, 'egreso', 81, 218),
    (13, 13, 3, 'egreso', 5, 490),
    (14, 14, 1, 'ingreso', 20, 483),
    (15, 15, 2, 'egreso', 75, 59),
    (16, 16, 4, 'ingreso', 30, 344),
    (17, 17, 4, 'egreso', 98, 453),
    (18, 18, 4, 'egreso', 25, 455),
    (19, 19, 1, 'ingreso', 143, 258),
    (20, 20, 1, 'egreso', 27, 322),
    (21, 21, 4, 'ingreso', 55, 52),
    (22, 22, 4, 'ingreso', 43, 360),
    (23, 23, 2, 'ingreso', 9, 472),
    (24, 24, 3, 'ingreso', 55, 384),
    (25, 25, 4, 'egreso', 10, 303),
    (26, 26, 1, 'egreso', 68, 81),
    (27, 27, 4, 'egreso', 26, 249),
    (28, 28, 4, 'egreso', 36, 258),
    (29, 29, 1, 'egreso', 175, 99),
    (30, 30, 1, 'ingreso', 31, 409),
    (31, 31, 4, 'egreso', 2, 110),
    (32, 32, 3, 'ingreso', 53, 270),
    (33, 33, 1, 'egreso', 2, 474),
    (34, 34, 3, 'ingreso', 34, 22),
    (35, 35, 3, 'egreso', 16, 21),
    (36, 36, 3, 'ingreso', 60, 334),
    (37, 37, 4, 'egreso', 15, 93),
    (38, 38, 3, 'egreso', 162, 27),
    (39, 39, 3, 'egreso', 44, 94),
    (40, 40, 1, 'ingreso', 29, 371),
    (41, 41, 4, 'egreso', 75, 432),
    (42, 42, 2, 'egreso', 43, 473),
    (43, 43, 3, 'egreso', 5, 322),
    (44, 44, 3, 'egreso', 55, 492),
    (45, 45, 1, 'egreso', 197, 129),
    (46, 46, 2, 'ingreso', 6, 69),
    (47, 47, 4, 'egreso', 84, 139),
    (48, 48, 2, 'ingreso', 46, 43),
    (49, 49, 3, 'ingreso', 101, 494),
    (50, 50, 2, 'ingreso', 6, 318),
    (51, 51, 2, 'ingreso', 20, 189),
    (52, 52, 1, 'ingreso', 149, 367),
    (53, 53, 2, 'ingreso', 7, 164),
    (54, 54, 3, 'ingreso', 76, 92),
    (55, 55, 3, 'egreso', 61, 201),
    (56, 56, 3, 'egreso', 42, 175),
    (57, 57, 2, 'egreso', 100, 22),
    (58, 58, 2, 'egreso', 24, 438),
    (59, 59, 2, 'egreso', 26, 392),
    (60, 60, 2, 'egreso', 14, 333),
    (61, 61, 3, 'egreso', 153, 121),
    (62, 62, 2, 'ingreso', 27, 106),
    (63, 63, 2, 'ingreso', 103, 187),
    (64, 64, 4, 'egreso', 21, 26),
    (65, 65, 4, 'egreso', 34, 362),
    (66, 66, 1, 'ingreso', 18, 42),
    (67, 67, 1, 'ingreso', 32, 163),
    (68, 68, 2, 'ingreso', 7, 88),
    (69, 69, 3, 'egreso', 103, 399),
    (70, 70, 3, 'ingreso', 100, 70),
    (71, 71, 4, 'egreso', 121, 159),
    (72, 72, 3, 'ingreso', 65, 197),
    (73, 73, 1, 'ingreso', 42, 338),
    (74, 74, 1, 'ingreso', 35, 255),
    (75, 75, 3, 'ingreso', 2, 93),
    (76, 76, 4, 'ingreso', 46, 142),
    (77, 77, 3, 'ingreso', 95, 55),
    (78, 78, 1, 'egreso', 90, 465),
    (79, 79, 1, 'egreso', 117, 248),
    (80, 80, 2, 'egreso', 115, 236);

-- -----------------------------------------------------------------------------
-- Ajuste de secuencias SERIAL
-- Necesario porque insertamos IDs explícitos: PostgreSQL no actualiza
-- el contador automático. Sin esto, un INSERT sin id fallaría por duplicado.
-- -----------------------------------------------------------------------------
SELECT setval(pg_get_serial_sequence('paises', 'id'), COALESCE((SELECT MAX(id) FROM paises), 1));
SELECT setval(pg_get_serial_sequence('ciudades', 'id'), COALESCE((SELECT MAX(id) FROM ciudades), 1));
SELECT setval(pg_get_serial_sequence('categorias', 'id'), COALESCE((SELECT MAX(id) FROM categorias), 1));
SELECT setval(pg_get_serial_sequence('subcategorias', 'id'), COALESCE((SELECT MAX(id) FROM subcategorias), 1));
SELECT setval(pg_get_serial_sequence('unidades_medida', 'id'), COALESCE((SELECT MAX(id) FROM unidades_medida), 1));
SELECT setval(pg_get_serial_sequence('productos', 'id'), COALESCE((SELECT MAX(id) FROM productos), 1));
SELECT setval(pg_get_serial_sequence('bodegas', 'id'), COALESCE((SELECT MAX(id) FROM bodegas), 1));
SELECT setval(pg_get_serial_sequence('proveedores', 'id'), COALESCE((SELECT MAX(id) FROM proveedores), 1));
SELECT setval(pg_get_serial_sequence('compras', 'id'), COALESCE((SELECT MAX(id) FROM compras), 1));
SELECT setval(pg_get_serial_sequence('detalle_compra', 'id'), COALESCE((SELECT MAX(id) FROM detalle_compra), 1));
SELECT setval(pg_get_serial_sequence('movimientos_inventario', 'id'), COALESCE((SELECT MAX(id) FROM movimientos_inventario), 1));

COMMIT;
