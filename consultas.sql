-- =============================================================================
-- consultas.sql — Guía de aprendizaje SQL
-- Proyecto: simulacro_db
-- =============================================================================
--
-- Propósito:
--   Ejemplos progresivos de SELECT, JOINs, agregaciones, vistas, transacciones
--   y ALTER TABLE usando el esquema real de RiwiSupply.
--
-- Requisitos previos:
--   1. docker compose up -d
--   2. psql ... -f db.sql
--   3. psql ... -f insert.sql
--
-- Cómo practicar:
--   - Ejecuta UNA sección a la vez (cada bloque entre líneas de guiones)
--   - Niveles 1–10: solo lectura (seguros)
--   - Nivel 11: crea vistas (CREATE VIEW)
--   - Nivel 12: transacciones; las que usan COMMIT modifican datos
--   - Nivel 13: ALTER TABLE; modifica la estructura del esquema
--   - Nivel 14: INDEX; crea índices para optimizar consultas
--
-- Documentación completa del proyecto: README.md
--
-- Estructura de una consulta SELECT:
--   SELECT   -> qué columnas quieres ver
--   FROM     -> de qué tabla(s)
--   WHERE    -> filtro de filas (opcional)
--   GROUP BY -> agrupar para calcular totales (opcional)
--   HAVING   -> filtrar grupos (opcional)
--   ORDER BY -> ordenar resultados (opcional)
--   LIMIT    -> limitar cantidad de filas (opcional)
-- =============================================================================


-- #############################################################################
-- NIVEL 1: CONSULTAS BÁSICAS
-- #############################################################################

-- -----------------------------------------------------------------------------
-- 1.1 SELECT * — Ver todos los datos de una tabla
-- -----------------------------------------------------------------------------
-- El asterisco (*) significa "todas las columnas".
-- Es útil para explorar, pero en producción conviene nombrar las columnas.

SELECT *
FROM paises;

-- Resultado esperado: 1 fila (Colombia)


-- -----------------------------------------------------------------------------
-- 1.2 SELECT columnas específicas — Elegir qué ver
-- -----------------------------------------------------------------------------
-- Solo traemos las columnas que necesitamos.
-- Ventajas: más legible, más rápido, menos tráfico de red.

SELECT id, nombre
FROM ciudades;

-- Resultado esperado: 5 ciudades (Bogotá, Barranquilla, Bucaramanga, Cali, Medellín)


-- -----------------------------------------------------------------------------
-- 1.3 Alias (AS) — Renombrar columnas en el resultado
-- -----------------------------------------------------------------------------
-- AS le da un nombre amigable a la columna en la salida.
-- La palabra AS es opcional: "nombre ciudad" funciona igual.

SELECT
    id          AS codigo_ciudad,
    nombre      AS ciudad
FROM ciudades;


-- -----------------------------------------------------------------------------
-- 1.4 DISTINCT — Eliminar filas repetidas
-- -----------------------------------------------------------------------------
-- Si varios proveedores están en la misma ciudad, DISTINCT devuelve
-- cada ciudad solo una vez.

SELECT DISTINCT ciudad_id
FROM proveedores;

-- Para ver el nombre de la ciudad en lugar del id, usamos JOIN (ver nivel 3).


-- -----------------------------------------------------------------------------
-- 1.5 ORDER BY — Ordenar resultados
-- -----------------------------------------------------------------------------
-- ASC  = ascendente  (A→Z, 1→9) — es el valor por defecto
-- DESC = descendente (Z→A, 9→1)

SELECT nombre, valor_total
FROM compras
ORDER BY valor_total DESC;

-- Ordenar por varias columnas: primero por fecha, luego por valor descendente.
SELECT fecha, valor_total, observaciones
FROM compras
ORDER BY fecha ASC, valor_total DESC;


-- -----------------------------------------------------------------------------
-- 1.6 LIMIT y OFFSET — Paginar resultados
-- -----------------------------------------------------------------------------
-- LIMIT  : cuántas filas devolver
-- OFFSET : cuántas filas saltar (útil para paginación: página 2, 3...)

SELECT id, nombre, valor_total
FROM compras
ORDER BY valor_total DESC
LIMIT 5;               -- Las 5 compras más caras

SELECT id, nombre, valor_total
FROM compras
ORDER BY valor_total DESC
LIMIT 5 OFFSET 5;      -- Compras en posición 6 a 10 (segunda "página")


-- #############################################################################
-- NIVEL 2: FILTROS CON WHERE
-- #############################################################################

-- -----------------------------------------------------------------------------
-- 2.1 Comparación simple (=, <>, >, <, >=, <=)
-- -----------------------------------------------------------------------------
-- WHERE filtra FILAS, no columnas. Solo pasan las filas que cumplen la condición.

SELECT id, nombre, nit, email
FROM proveedores
WHERE ciudad_id = 1;    -- Proveedores en Bogotá (ciudad_id = 1)

SELECT id, fecha, valor_total
FROM compras
WHERE valor_total > 3000000;   -- Compras mayores a $3.000.000


-- -----------------------------------------------------------------------------
-- 2.2 AND / OR — Combinar condiciones
-- -----------------------------------------------------------------------------
-- AND : ambas condiciones deben cumplirse
-- OR  : al menos una debe cumplirse
-- Usa paréntesis cuando mezcles AND y OR para evitar ambigüedad.

SELECT id, fecha, valor_total, proveedor_id
FROM compras
WHERE valor_total >= 1000000
  AND valor_total <= 5000000;

-- Equivalente más legible con BETWEEN (ver 2.4)

SELECT id, nombre, subcategoria_id
FROM productos
WHERE subcategoria_id = 3    -- Cables
   OR subcategoria_id = 7;   -- Tuberías


-- -----------------------------------------------------------------------------
-- 2.3 IN — Filtrar por lista de valores
-- -----------------------------------------------------------------------------
-- Más limpio que escribir OR OR OR...

SELECT id, nombre, subcategoria_id
FROM productos
WHERE subcategoria_id IN (3, 7);   -- Cables o Tuberías

SELECT id, nombre, ciudad_id
FROM bodegas
WHERE ciudad_id IN (1, 4, 5);      -- Bodegas en Bogotá, Cali o Medellín


-- -----------------------------------------------------------------------------
-- 2.4 BETWEEN — Rango de valores
-- -----------------------------------------------------------------------------
-- Incluye ambos extremos (>= inicio AND <= fin).

SELECT id, fecha, valor_total
FROM compras
WHERE valor_total BETWEEN 500000 AND 2000000;

SELECT id, fecha, valor_total
FROM compras
WHERE fecha BETWEEN '2024-01-01' AND '2024-12-31';   -- Compras del 2024


-- -----------------------------------------------------------------------------
-- 2.5 LIKE e ILIKE — Búsqueda por patrón de texto
-- -----------------------------------------------------------------------------
-- % = cualquier cantidad de caracteres (incluso cero)
-- _ = exactamente un carácter
-- ILIKE = igual que LIKE pero sin distinguir mayúsculas (solo PostgreSQL)

SELECT id, nombre, descripcion
FROM productos
WHERE nombre LIKE '%PVC%';          -- Nombre contiene "PVC"

SELECT id, nombre, email
FROM proveedores
WHERE email LIKE '%@gmail.com';     -- Emails de Gmail

SELECT id, nombre
FROM categorias
WHERE nombre ILIKE '%eléctrico%';   -- "Eléctrico" sin importar mayúsculas


-- -----------------------------------------------------------------------------
-- 2.6 IS NULL / IS NOT NULL — Tratar valores vacíos
-- -----------------------------------------------------------------------------
-- NULL = "sin valor" / desconocido. NO uses = NULL (siempre da falso).
-- SIEMPRE usa IS NULL o IS NOT NULL.

SELECT id, fecha, valor_total, observaciones
FROM compras
WHERE observaciones IS NULL;        -- Compras sin observación

SELECT id, fecha, valor_total, observaciones
FROM compras
WHERE observaciones IS NOT NULL;


-- #############################################################################
-- NIVEL 3: JOINs — Unir tablas relacionadas
-- #############################################################################
-- Las FK (claves foráneas) conectan tablas. JOIN combina filas según esa relación.
--
-- Tipos principales:
--   INNER JOIN  -> solo filas que tienen coincidencia en AMBAS tablas
--   LEFT JOIN   -> todas las filas de la izquierda + coincidencias de la derecha
--   RIGHT JOIN  -> lo inverso del LEFT
--   FULL JOIN   -> todas las filas de ambas tablas

-- -----------------------------------------------------------------------------
-- 3.1 INNER JOIN — La unión más común
-- -----------------------------------------------------------------------------
-- Trae proveedores CON su ciudad. Si un proveedor no tuviera ciudad válida,
-- no aparecería (INNER excluye sin coincidencia).

SELECT
    p.id            AS proveedor_id,
    p.nombre        AS proveedor,
    p.nit,
    c.nombre        AS ciudad
FROM proveedores p
INNER JOIN ciudades c ON c.id = p.ciudad_id;

-- Convención: alias cortos (p = proveedores, c = ciudades) facilita la lectura.


-- -----------------------------------------------------------------------------
-- 3.2 JOIN encadenados — Varias tablas
-- -----------------------------------------------------------------------------
-- Producto -> subcategoría -> categoría -> unidad de medida

SELECT
    prod.id             AS producto_id,
    prod.nombre         AS producto,
    sub.nombre          AS subcategoria,
    cat.nombre          AS categoria,
    um.nombre           AS unidad,
    um.abreviatura
FROM productos prod
INNER JOIN subcategorias sub  ON sub.id  = prod.subcategoria_id
INNER JOIN categorias cat     ON cat.id  = sub.categoria_id
INNER JOIN unidades_medida um ON um.id   = prod.unidad_medida_id
ORDER BY cat.nombre, prod.nombre;


-- -----------------------------------------------------------------------------
-- 3.3 LEFT JOIN — Incluir filas sin coincidencia
-- -----------------------------------------------------------------------------
-- Útil para encontrar registros "huérfanos" o ver todo aunque falte relación.
-- LEFT JOIN ciudades: todas las ciudades, aunque no tengan bodega.

SELECT
    c.id            AS ciudad_id,
    c.nombre        AS ciudad,
    b.nombre        AS bodega
FROM ciudades c
LEFT JOIN bodegas b ON b.ciudad_id = c.id
ORDER BY c.nombre;

-- Ciudades sin bodega tendrán bodega = NULL (ej: Bucaramanga).


-- -----------------------------------------------------------------------------
-- 3.4 Compra completa — Unir toda la cadena de compra
-- -----------------------------------------------------------------------------

SELECT
    comp.id             AS compra_id,
    comp.fecha,
    prov.nombre         AS proveedor,
    ciud.nombre         AS ciudad_proveedor,
    prod.nombre         AS producto,
    det.cantidad,
    det.precio_unitario,
    det.subtotal,
    comp.valor_total    AS total_compra,
    comp.observaciones
FROM compras comp
INNER JOIN proveedores prov      ON prov.id = comp.proveedor_id
INNER JOIN ciudades ciud         ON ciud.id = prov.ciudad_id
INNER JOIN detalle_compra det    ON det.compra_id = comp.id
INNER JOIN productos prod        ON prod.id = det.producto_id
ORDER BY comp.fecha DESC
LIMIT 10;


-- #############################################################################
-- NIVEL 4: FUNCIONES DE AGREGACIÓN
-- #############################################################################
-- Calculan UN valor a partir de MUCHAS filas.
--
--   COUNT()  -> contar filas
--   SUM()    -> sumar valores
--   AVG()    -> promedio
--   MIN()    -> valor mínimo
--   MAX()    -> valor máximo

-- -----------------------------------------------------------------------------
-- 4.1 Agregaciones simples (toda la tabla)
-- -----------------------------------------------------------------------------

SELECT COUNT(*)                    AS total_compras
FROM compras;

SELECT
    COUNT(*)                       AS total_compras,
    SUM(valor_total)               AS monto_total,
    AVG(valor_total)               AS promedio_compra,
    MIN(valor_total)               AS compra_mas_barata,
    MAX(valor_total)               AS compra_mas_cara
FROM compras;

SELECT COUNT(*)                    AS compras_sin_observacion
FROM compras
WHERE observaciones IS NULL;


-- -----------------------------------------------------------------------------
-- 4.2 GROUP BY — Agregar por grupos
-- -----------------------------------------------------------------------------
-- GROUP BY divide las filas en grupos y aplica la agregación a cada grupo.
-- Regla: toda columna en SELECT debe estar en GROUP BY o dentro de una agregación.

SELECT
    proveedor_id,
    COUNT(*)                       AS cantidad_compras,
    SUM(valor_total)               AS total_gastado
FROM compras
GROUP BY proveedor_id
ORDER BY total_gastado DESC;


-- -----------------------------------------------------------------------------
-- 4.3 GROUP BY con JOIN — Agrupar con nombres legibles
-- -----------------------------------------------------------------------------

SELECT
    prov.nombre                    AS proveedor,
    ciud.nombre                    AS ciudad,
    COUNT(comp.id)                 AS num_compras,
    SUM(comp.valor_total)          AS total_compras,
    ROUND(AVG(comp.valor_total), 2) AS promedio_compra
FROM compras comp
INNER JOIN proveedores prov ON prov.id = comp.proveedor_id
INNER JOIN ciudades ciud    ON ciud.id = prov.ciudad_id
GROUP BY prov.id, prov.nombre, ciud.nombre
ORDER BY total_compras DESC;


-- -----------------------------------------------------------------------------
-- 4.4 HAVING — Filtrar DESPUÉS de agrupar
-- -----------------------------------------------------------------------------
-- WHERE  filtra filas ANTES de agrupar.
-- HAVING filtra grupos DESPUÉS de agrupar.

SELECT
    proveedor_id,
    COUNT(*)           AS num_compras,
    SUM(valor_total)   AS total
FROM compras
GROUP BY proveedor_id
HAVING COUNT(*) > 10              -- Solo proveedores con más de 10 compras
ORDER BY total DESC;


-- #############################################################################
-- NIVEL 5: SUBCONSULTAS
-- #############################################################################
-- Una consulta dentro de otra. Se evalúa primero la interna, luego la externa.

-- -----------------------------------------------------------------------------
-- 5.1 Subconsulta en WHERE (escalar)
-- -----------------------------------------------------------------------------
-- Compras cuyo valor supera el promedio general.

SELECT id, fecha, valor_total
FROM compras
WHERE valor_total > (
    SELECT AVG(valor_total)
    FROM compras
);


-- -----------------------------------------------------------------------------
-- 5.2 Subconsulta con IN
-- -----------------------------------------------------------------------------
-- Productos que alguna vez se compraron.

SELECT id, nombre, descripcion
FROM productos
WHERE id IN (
    SELECT DISTINCT producto_id
    FROM detalle_compra
);

-- Productos que NUNCA se compraron (anti-join con NOT IN).

SELECT id, nombre
FROM productos
WHERE id NOT IN (
    SELECT producto_id
    FROM detalle_compra
);


-- -----------------------------------------------------------------------------
-- 5.3 Subconsulta en FROM (tabla derivada)
-- -----------------------------------------------------------------------------
-- Primero calculamos totales por proveedor; luego filtramos esa "tabla temporal".

SELECT *
FROM (
    SELECT
        prov.nombre        AS proveedor,
        SUM(comp.valor_total) AS total
    FROM compras comp
    INNER JOIN proveedores prov ON prov.id = comp.proveedor_id
    GROUP BY prov.id, prov.nombre
) AS resumen_proveedores
WHERE total > 20000000
ORDER BY total DESC;


-- #############################################################################
-- NIVEL 6: CASE WHEN — Lógica condicional
-- #############################################################################

-- -----------------------------------------------------------------------------
-- 6.1 Clasificar compras por monto
-- -----------------------------------------------------------------------------

SELECT
    id,
    fecha,
    valor_total,
    CASE
        WHEN valor_total < 500000    THEN 'Baja'
        WHEN valor_total < 2000000   THEN 'Media'
        WHEN valor_total < 5000000   THEN 'Alta'
        ELSE 'Muy alta'
    END AS clasificacion_monto
FROM compras
ORDER BY valor_total DESC;


-- -----------------------------------------------------------------------------
-- 6.2 CASE en agregaciones (contar por categoría custom)
-- -----------------------------------------------------------------------------

SELECT
    COUNT(CASE WHEN valor_total < 1000000  THEN 1 END) AS compras_pequenas,
    COUNT(CASE WHEN valor_total >= 1000000
               AND valor_total < 5000000 THEN 1 END)   AS compras_medianas,
    COUNT(CASE WHEN valor_total >= 5000000 THEN 1 END) AS compras_grandes
FROM compras;


-- #############################################################################
-- NIVEL 7: CTE (WITH) — Consultas con nombre temporal
-- #############################################################################
-- CTE = Common Table Expression. Hace el SQL más legible que subconsultas anidadas.
-- Se define al inicio con WITH y se usa como una tabla temporal en la misma consulta.

-- -----------------------------------------------------------------------------
-- 7.1 Un CTE simple
-- -----------------------------------------------------------------------------

WITH compras_por_proveedor AS (
    SELECT
        proveedor_id,
        COUNT(*)             AS num_compras,
        SUM(valor_total)     AS total
    FROM compras
    GROUP BY proveedor_id
)
SELECT
    prov.nombre,
    cpp.num_compras,
    cpp.total
FROM compras_por_proveedor cpp
INNER JOIN proveedores prov ON prov.id = cpp.proveedor_id
ORDER BY cpp.total DESC;


-- -----------------------------------------------------------------------------
-- 7.2 Varios CTE encadenados
-- -----------------------------------------------------------------------------

WITH
ventas_producto AS (
    SELECT
        producto_id,
        SUM(cantidad)        AS unidades_compradas,
        SUM(subtotal)        AS ingreso_total
    FROM detalle_compra
    GROUP BY producto_id
),
ranking AS (
    SELECT
        vp.*,
        prod.nombre,
        RANK() OVER (ORDER BY vp.ingreso_total DESC) AS posicion
    FROM ventas_producto vp
    INNER JOIN productos prod ON prod.id = vp.producto_id
)
SELECT *
FROM ranking
WHERE posicion <= 3;    -- Top 3 productos por ingreso


-- #############################################################################
-- NIVEL 8: FUNCIONES DE VENTANA (WINDOW FUNCTIONS)
-- #############################################################################
-- Calculan valores por fila SIN colapsar el resultado (a diferencia de GROUP BY).
-- Sintaxis: FUNCION() OVER (PARTITION BY ... ORDER BY ...)

-- -----------------------------------------------------------------------------
-- 8.1 ROW_NUMBER, RANK, DENSE_RANK — Ranking
-- -----------------------------------------------------------------------------
-- ROW_NUMBER : 1, 2, 3, 4... (sin empates repetidos)
-- RANK       : 1, 2, 2, 4... (empate salta número)
-- DENSE_RANK : 1, 2, 2, 3... (empate no salta)

SELECT
    id,
    fecha,
    valor_total,
    ROW_NUMBER() OVER (ORDER BY valor_total DESC)  AS fila,
    RANK()       OVER (ORDER BY valor_total DESC)  AS ranking,
    DENSE_RANK() OVER (ORDER BY valor_total DESC)  AS ranking_denso
FROM compras
ORDER BY valor_total DESC
LIMIT 15;


-- -----------------------------------------------------------------------------
-- 8.2 PARTITION BY — Ranking dentro de grupos
-- -----------------------------------------------------------------------------
-- Las compras más caras DE CADA proveedor.

SELECT
    proveedor_id,
    id          AS compra_id,
    fecha,
    valor_total,
    RANK() OVER (
        PARTITION BY proveedor_id
        ORDER BY valor_total DESC
    ) AS ranking_en_proveedor
FROM compras
ORDER BY proveedor_id, ranking_en_proveedor;


-- -----------------------------------------------------------------------------
-- 8.3 SUM() OVER — Total acumulado y comparación con grupo
-- -----------------------------------------------------------------------------

SELECT
    comp.id,
    comp.fecha,
    prov.nombre         AS proveedor,
    comp.valor_total,
    SUM(comp.valor_total) OVER (PARTITION BY comp.proveedor_id) AS total_proveedor,
    ROUND(
        100.0 * comp.valor_total / SUM(comp.valor_total) OVER (PARTITION BY comp.proveedor_id),
        2
    ) AS porcentaje_del_proveedor
FROM compras comp
INNER JOIN proveedores prov ON prov.id = comp.proveedor_id
ORDER BY prov.nombre, comp.fecha;


-- #############################################################################
-- NIVEL 9: CONSULTAS DE INVENTARIO (dominio del negocio)
-- #############################################################################

-- -----------------------------------------------------------------------------
-- 9.1 Movimientos de inventario con contexto completo
-- -----------------------------------------------------------------------------

SELECT
    mov.id              AS movimiento_id,
    bod.nombre          AS bodega,
    ciud.nombre         AS ciudad_bodega,
    prod.nombre         AS producto,
    mov.tipo,
    mov.cantidad,
    mov.stock_actual,
    comp.fecha          AS fecha_compra,
    prov.nombre         AS proveedor
FROM movimientos_inventario mov
INNER JOIN bodegas bod           ON bod.id  = mov.bodega_id
INNER JOIN ciudades ciud         ON ciud.id = bod.ciudad_id
INNER JOIN detalle_compra det    ON det.id  = mov.detalle_compra_id
INNER JOIN productos prod        ON prod.id = det.producto_id
INNER JOIN compras comp          ON comp.id = det.compra_id
INNER JOIN proveedores prov      ON prov.id = comp.proveedor_id
ORDER BY comp.fecha DESC
LIMIT 20;


-- -----------------------------------------------------------------------------
-- 9.2 Balance ingresos vs egresos por bodega
-- -----------------------------------------------------------------------------

SELECT
    bod.nombre                                          AS bodega,
    SUM(CASE WHEN mov.tipo = 'ingreso' THEN mov.cantidad ELSE 0 END) AS total_ingresos,
    SUM(CASE WHEN mov.tipo = 'egreso'  THEN mov.cantidad ELSE 0 END) AS total_egresos,
    SUM(CASE WHEN mov.tipo = 'ingreso' THEN mov.cantidad ELSE 0 END)
  - SUM(CASE WHEN mov.tipo = 'egreso'  THEN mov.cantidad ELSE 0 END) AS balance_unidades
FROM movimientos_inventario mov
INNER JOIN bodegas bod ON bod.id = mov.bodega_id
GROUP BY bod.id, bod.nombre
ORDER BY balance_unidades DESC;


-- -----------------------------------------------------------------------------
-- 9.3 Stock actual por bodega y producto (último movimiento registrado)
-- -----------------------------------------------------------------------------
-- Para cada par (bodega, producto) tomamos el movimiento con id más alto,
-- porque stock_actual refleja el saldo después de ese movimiento.

SELECT DISTINCT ON (mov.bodega_id, det.producto_id)
    bod.nombre          AS bodega,
    prod.nombre         AS producto,
    mov.tipo            AS ultimo_tipo,
    mov.cantidad        AS ultima_cantidad,
    mov.stock_actual,
    comp.fecha          AS fecha_ultimo_movimiento
FROM movimientos_inventario mov
INNER JOIN bodegas bod        ON bod.id  = mov.bodega_id
INNER JOIN detalle_compra det ON det.id  = mov.detalle_compra_id
INNER JOIN productos prod     ON prod.id = det.producto_id
INNER JOIN compras comp       ON comp.id = det.compra_id
ORDER BY mov.bodega_id, det.producto_id, mov.id DESC;


-- #############################################################################
-- NIVEL 10: CONSULTAS AVANZADAS
-- #############################################################################
-- Operadores de conjuntos: UNION, INTERSECT, EXCEPT
-- También: EXISTS, fechas, auditoría, reportes con CTE + window functions

-- -----------------------------------------------------------------------------
-- 10.1 EXISTS — Verificar si existe relación (más eficiente que IN en muchos casos)
-- -----------------------------------------------------------------------------
-- Proveedores que tienen al menos una compra superior a $5.000.000.

SELECT
    prov.id,
    prov.nombre,
    prov.nit
FROM proveedores prov
WHERE EXISTS (
    SELECT 1
    FROM compras comp
    WHERE comp.proveedor_id = prov.id
      AND comp.valor_total > 5000000
);


-- -----------------------------------------------------------------------------
-- 10.2 NOT EXISTS — Proveedores sin compras registradas
-- -----------------------------------------------------------------------------

SELECT
    prov.id,
    prov.nombre,
    ciud.nombre AS ciudad
FROM proveedores prov
INNER JOIN ciudades ciud ON ciud.id = prov.ciudad_id
WHERE NOT EXISTS (
    SELECT 1
    FROM compras comp
    WHERE comp.proveedor_id = prov.id
);


-- -----------------------------------------------------------------------------
-- 10.3 UNION — Combinar resultados de dos consultas
-- -----------------------------------------------------------------------------
-- Las columnas deben ser del mismo tipo y cantidad.
-- UNION     elimina duplicados; UNION ALL los conserva (más rápido).

SELECT nombre, 'Ciudad'    AS tipo FROM ciudades
UNION ALL
SELECT nombre, 'Bodega'    AS tipo FROM bodegas
UNION ALL
SELECT nombre, 'Proveedor' AS tipo FROM proveedores
ORDER BY tipo, nombre;


-- -----------------------------------------------------------------------------
-- 10.4 INTERSECT — Filas que aparecen en AMBAS consultas
-- -----------------------------------------------------------------------------
-- Devuelve solo los valores que existen en la primera consulta Y en la segunda.
-- Requisito: mismo número de columnas y tipos compatibles.
-- INTERSECT elimina duplicados (como UNION, no como UNION ALL).

-- Ciudades que tienen bodega Y también tienen proveedor
SELECT ciudad_id FROM bodegas
INTERSECT
SELECT ciudad_id FROM proveedores;

-- Con nombres legibles (mismo número de columnas en ambas partes)
SELECT c.nombre AS ciudad
FROM ciudades c
INNER JOIN bodegas b ON b.ciudad_id = c.id
INTERSECT
SELECT c.nombre
FROM ciudades c
INNER JOIN proveedores p ON p.ciudad_id = c.id;

-- Productos comprados en compras caras (> 3M) Y en compras baratas (< 500K)
SELECT producto_id
FROM detalle_compra det
INNER JOIN compras comp ON comp.id = det.compra_id
WHERE comp.valor_total > 3000000
INTERSECT
SELECT producto_id
FROM detalle_compra det
INNER JOIN compras comp ON comp.id = det.compra_id
WHERE comp.valor_total < 500000;


-- -----------------------------------------------------------------------------
-- 10.5 EXCEPT — Filas de la primera consulta que NO están en la segunda
-- -----------------------------------------------------------------------------
-- También llamado MINUS en otros motores (Oracle). En PostgreSQL es EXCEPT.
-- Orden importa: A EXCEPT B ≠ B EXCEPT A

-- Ciudades con proveedores pero SIN bodega
SELECT ciudad_id FROM proveedores
EXCEPT
SELECT ciudad_id FROM bodegas;

SELECT c.nombre AS ciudad_sin_bodega
FROM ciudades c
WHERE c.id IN (
    SELECT ciudad_id FROM proveedores
    EXCEPT
    SELECT ciudad_id FROM bodegas
);

-- Productos que se compraron pero NO tienen movimiento de egreso en inventario
SELECT DISTINCT det.producto_id
FROM detalle_compra det
EXCEPT
SELECT DISTINCT det.producto_id
FROM movimientos_inventario mov
INNER JOIN detalle_compra det ON det.id = mov.detalle_compra_id
WHERE mov.tipo = 'egreso';

-- Proveedores con compras registradas EXCEPT los que solo tienen compras < 100K
SELECT DISTINCT proveedor_id FROM compras
EXCEPT
SELECT proveedor_id FROM compras WHERE valor_total < 100000;


-- -----------------------------------------------------------------------------
-- 10.6 Funciones de fecha (PostgreSQL)
-- -----------------------------------------------------------------------------

SELECT
    DATE_TRUNC('month', fecha)     AS mes,
    COUNT(*)                       AS num_compras,
    SUM(valor_total)               AS total_mes
FROM compras
WHERE fecha IS NOT NULL
GROUP BY DATE_TRUNC('month', fecha)
ORDER BY mes;

SELECT
    EXTRACT(YEAR  FROM fecha) AS anio,
    EXTRACT(MONTH FROM fecha) AS mes,
    COUNT(*)                  AS compras
FROM compras
WHERE fecha IS NOT NULL
GROUP BY EXTRACT(YEAR FROM fecha), EXTRACT(MONTH FROM fecha)
ORDER BY anio, mes;


-- -----------------------------------------------------------------------------
-- 10.7 Validación de datos — ¿subtotal = cantidad × precio_unitario?
-- -----------------------------------------------------------------------------
-- Consulta de auditoría: detectar inconsistencias en detalle_compra.

SELECT
    det.id,
    det.cantidad,
    det.precio_unitario,
    det.subtotal,
    det.cantidad * det.precio_unitario AS subtotal_calculado,
    det.subtotal - (det.cantidad * det.precio_unitario) AS diferencia
FROM detalle_compra det
WHERE det.subtotal <> det.cantidad * det.precio_unitario;


-- -----------------------------------------------------------------------------
-- 10.8 Reporte ejecutivo — Vista consolidada con CTE + window + joins
-- -----------------------------------------------------------------------------

WITH
metricas_proveedor AS (
    SELECT
        comp.proveedor_id,
        COUNT(comp.id)                              AS total_compras,
        SUM(comp.valor_total)                       AS monto_total,
        AVG(comp.valor_total)                       AS ticket_promedio,
        MIN(comp.fecha)                               AS primera_compra,
        MAX(comp.fecha)                               AS ultima_compra
    FROM compras comp
    WHERE comp.fecha IS NOT NULL
    GROUP BY comp.proveedor_id
),
productos_por_proveedor AS (
    SELECT
        comp.proveedor_id,
        COUNT(DISTINCT det.producto_id)             AS productos_distintos
    FROM compras comp
    INNER JOIN detalle_compra det ON det.compra_id = comp.id
    GROUP BY comp.proveedor_id
)
SELECT
    prov.nombre                                     AS proveedor,
    ciud.nombre                                     AS ciudad,
    mp.total_compras,
    mp.monto_total,
    ROUND(mp.ticket_promedio, 0)                    AS ticket_promedio,
    ppp.productos_distintos,
    mp.primera_compra,
    mp.ultima_compra,
    RANK() OVER (ORDER BY mp.monto_total DESC)      AS ranking_por_monto
FROM metricas_proveedor mp
INNER JOIN proveedores prov         ON prov.id = mp.proveedor_id
INNER JOIN ciudades ciud            ON ciud.id = prov.ciudad_id
LEFT JOIN productos_por_proveedor ppp ON ppp.proveedor_id = mp.proveedor_id
ORDER BY mp.monto_total DESC;


-- -----------------------------------------------------------------------------
-- 10.9 Self-join conceptual — Comparar compras consecutivas por proveedor
-- -----------------------------------------------------------------------------
-- Para cada proveedor, comparar cada compra con la anterior en el tiempo.

SELECT
    actual.proveedor_id,
    prov.nombre,
    anterior.fecha          AS fecha_anterior,
    actual.fecha            AS fecha_actual,
    anterior.valor_total    AS monto_anterior,
    actual.valor_total      AS monto_actual,
    actual.valor_total - anterior.valor_total AS diferencia
FROM compras actual
INNER JOIN proveedores prov ON prov.id = actual.proveedor_id
INNER JOIN compras anterior
    ON anterior.proveedor_id = actual.proveedor_id
   AND anterior.fecha < actual.fecha
WHERE actual.fecha IS NOT NULL
  AND anterior.fecha IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM compras intermedia
      WHERE intermedia.proveedor_id = actual.proveedor_id
        AND intermedia.fecha > anterior.fecha
        AND intermedia.fecha < actual.fecha
  )
ORDER BY prov.nombre, actual.fecha
LIMIT 20;


-- #############################################################################
-- NIVEL 11: VISTAS (VIEWS)
-- #############################################################################
-- Una VISTA es una consulta guardada con nombre. Se comporta como una tabla
-- virtual: no duplica datos (por defecto), pero simplifica consultas repetidas.
--
-- Ventajas:
--   - Reutilizar consultas complejas sin reescribirlas
--   - Ocultar complejidad a quien solo consulta (ej: reportes)
--   - Centralizar lógica: si cambias la vista, todos los SELECT se actualizan
--
-- Sintaxis básica:
--   CREATE [OR REPLACE] VIEW nombre_vista AS <consulta>;
--   SELECT * FROM nombre_vista;
--   DROP VIEW IF EXISTS nombre_vista;


-- -----------------------------------------------------------------------------
-- 11.1 Crear una vista simple
-- -----------------------------------------------------------------------------
-- Guardamos la relación proveedor + ciudad para no hacer el JOIN cada vez.

CREATE OR REPLACE VIEW v_proveedores_ciudad AS
SELECT
    p.id            AS proveedor_id,
    p.nombre        AS proveedor,
    p.nit,
    p.telefono,
    p.email,
    c.nombre        AS ciudad
FROM proveedores p
INNER JOIN ciudades c ON c.id = p.ciudad_id;

-- Usar la vista como si fuera una tabla:
SELECT * FROM v_proveedores_ciudad;

SELECT proveedor, ciudad
FROM v_proveedores_ciudad
WHERE ciudad = 'Bogotá D.C.';


-- -----------------------------------------------------------------------------
-- 11.2 Vista con joins múltiples — Catálogo de productos
-- -----------------------------------------------------------------------------

CREATE OR REPLACE VIEW v_catalogo_productos AS
SELECT
    prod.id             AS producto_id,
    prod.nombre         AS producto,
    prod.descripcion,
    sub.nombre          AS subcategoria,
    cat.nombre          AS categoria,
    um.nombre           AS unidad,
    um.abreviatura
FROM productos prod
INNER JOIN subcategorias sub  ON sub.id  = prod.subcategoria_id
INNER JOIN categorias cat     ON cat.id  = sub.categoria_id
INNER JOIN unidades_medida um ON um.id   = prod.unidad_medida_id;

SELECT producto, categoria, subcategoria, abreviatura
FROM v_catalogo_productos
ORDER BY categoria, producto;


-- -----------------------------------------------------------------------------
-- 11.3 Vista de reporte — Resumen de compras por proveedor
-- -----------------------------------------------------------------------------
-- Las vistas pueden incluir agregaciones (GROUP BY).

CREATE OR REPLACE VIEW v_resumen_compras_proveedor AS
SELECT
    prov.id                         AS proveedor_id,
    prov.nombre                     AS proveedor,
    ciud.nombre                     AS ciudad,
    COUNT(comp.id)                  AS total_compras,
    COALESCE(SUM(comp.valor_total), 0) AS monto_total,
    COALESCE(ROUND(AVG(comp.valor_total), 2), 0) AS ticket_promedio
FROM proveedores prov
INNER JOIN ciudades ciud ON ciud.id = prov.ciudad_id
LEFT JOIN compras comp   ON comp.proveedor_id = prov.id
GROUP BY prov.id, prov.nombre, ciud.nombre;

-- LEFT JOIN en proveedores: incluye proveedores aunque no tengan compras.
-- COALESCE: reemplaza NULL por 0 para evitar errores de suma.
-- ROUND: redondea el ticket promedio a 2 decimales.

SELECT *
FROM v_resumen_compras_proveedor
ORDER BY monto_total DESC;


-- -----------------------------------------------------------------------------
-- 11.4 Vista de inventario — Movimientos con contexto
-- -----------------------------------------------------------------------------

CREATE OR REPLACE VIEW v_movimientos_detalle AS
SELECT
    mov.id              AS movimiento_id,
    bod.nombre          AS bodega,
    prod.nombre         AS producto,
    mov.tipo,
    mov.cantidad,
    mov.stock_actual,
    comp.fecha          AS fecha_compra,
    prov.nombre         AS proveedor
FROM movimientos_inventario mov
INNER JOIN bodegas bod        ON bod.id  = mov.bodega_id
INNER JOIN detalle_compra det ON det.id  = mov.detalle_compra_id
INNER JOIN productos prod    ON prod.id = det.producto_id
INNER JOIN compras comp      ON comp.id = det.compra_id
INNER JOIN proveedores prov  ON prov.id = comp.proveedor_id;

SELECT bodega, producto, tipo, cantidad, stock_actual
FROM v_movimientos_detalle
WHERE tipo = 'egreso'
ORDER BY fecha_compra DESC
LIMIT 10;


-- -----------------------------------------------------------------------------
-- 11.5 Consultar una vista con filtros y ordenamiento
-- -----------------------------------------------------------------------------
-- Las vistas aceptan WHERE, ORDER BY, JOIN con otras tablas, etc.

SELECT
    proveedor,
    ciudad,
    total_compras,
    monto_total
FROM v_resumen_compras_proveedor
WHERE total_compras > 10
ORDER BY monto_total DESC;


-- -----------------------------------------------------------------------------
-- 11.6 Modificar una vista — CREATE OR REPLACE
-- -----------------------------------------------------------------------------
-- No hace falta DROP: OR REPLACE sobrescribe la definición si ya existe.

CREATE OR REPLACE VIEW v_proveedores_ciudad AS
SELECT
    p.id            AS proveedor_id,
    p.nombre        AS proveedor,
    p.nit,
    p.email,
    c.nombre        AS ciudad,
    pa.nombre       AS pais          -- columna nueva agregada
FROM proveedores p
INNER JOIN ciudades c  ON c.id  = p.ciudad_id
INNER JOIN paises pa    ON pa.id = c.pais_id;

SELECT * FROM v_proveedores_ciudad;


-- -----------------------------------------------------------------------------
-- 11.7 Eliminar vistas — DROP VIEW
-- -----------------------------------------------------------------------------
-- IF EXISTS evita error si la vista no existe.
-- Ejecuta solo cuando quieras limpiar (al final de la práctica).

-- DROP VIEW IF EXISTS v_movimientos_detalle;
-- DROP VIEW IF EXISTS v_resumen_compras_proveedor;
-- DROP VIEW IF EXISTS v_catalogo_productos;
-- DROP VIEW IF EXISTS v_proveedores_ciudad;


-- #############################################################################
-- NIVEL 12: TRANSACCIONES — COMMIT, ROLLBACK y SAVEPOINT
-- #############################################################################
-- Una TRANSACCIÓN agrupa varias operaciones en una unidad atómica:
--   o se aplican TODAS, o no se aplica NINGUNA.
--
-- Comandos principales (PostgreSQL):
--   BEGIN;                  -- Inicia la transacción (también: START TRANSACTION;)
--   COMMIT;                 -- Confirma los cambios (permanentes)
--   ROLLBACK;               -- Deshace TODO desde el último BEGIN
--   SAVEPOINT nombre;       -- Marca un punto intermedio dentro de la transacción
--   ROLLBACK TO SAVEPOINT nombre;  -- Deshace solo hasta ese punto
--   RELEASE SAVEPOINT nombre;      -- Elimina el savepoint (opcional)
--
-- IMPORTANTE para practicar:
--   - Ejecuta cada bloque de transacción COMPLETO (desde BEGIN hasta COMMIT/ROLLBACK)
--   - Los ejemplos con ROLLBACK no modifican datos permanentemente
--   - Los ejemplos con COMMIT sí guardan cambios: úsalos con cuidado


-- -----------------------------------------------------------------------------
-- 12.1 Transacción básica con COMMIT — Confirmar cambios
-- -----------------------------------------------------------------------------
-- Escenario: registrar una observación en una compra existente.
-- COMMIT hace permanentes los cambios.

BEGIN;

UPDATE compras
SET observaciones = 'Revisado en auditoría'
WHERE id = 1;

-- Verificar antes de confirmar (aún dentro de la transacción):
SELECT id, fecha, valor_total, observaciones
FROM compras
WHERE id = 1;

COMMIT;   -- Los cambios quedan guardados

-- Para revertir manualmente después (fuera de este ejemplo):
-- UPDATE compras SET observaciones = NULL WHERE id = 1;


-- -----------------------------------------------------------------------------
-- 12.2 Transacción con ROLLBACK — Deshacer todo
-- -----------------------------------------------------------------------------
-- Escenario: intentamos borrar una compra, pero nos arrepentimos.
-- ROLLBACK deshace TODAS las operaciones desde el BEGIN.

BEGIN;

DELETE FROM compras
WHERE id = 9999;   -- id que no existe, no borra nada real

UPDATE compras
SET observaciones = 'Este cambio NO se guardará'
WHERE id = 2;

-- Ver el cambio temporal (solo visible en esta sesión):
SELECT id, observaciones FROM compras WHERE id = 2;

ROLLBACK;   -- Deshace el UPDATE; observaciones vuelve a su valor anterior

-- Confirmar que no hubo cambio:
SELECT id, observaciones FROM compras WHERE id = 2;


-- -----------------------------------------------------------------------------
-- 12.3 SAVEPOINT — Punto de control intermedio
-- -----------------------------------------------------------------------------
-- Permite deshacer PARTE de la transacción sin cancelar todo.
--
-- Flujo:
--   BEGIN
--     operación A        ✅ se mantiene si haces ROLLBACK TO después
--     SAVEPOINT sp1
--     operación B        ❌ se deshace con ROLLBACK TO sp1
--     operación C
--   ROLLBACK TO SAVEPOINT sp1  → solo B y C se deshacen
--   COMMIT                     → A queda confirmada

BEGIN;

-- Paso 1: cambio que QUEREMOS conservar
UPDATE compras
SET observaciones = 'Paso 1 confirmado'
WHERE id = 3;

SAVEPOINT despues_paso_1;

-- Paso 2: cambio que queremos DESHACER
UPDATE compras
SET observaciones = 'Paso 2 - esto se revierte'
WHERE id = 4;

UPDATE compras
SET valor_total = 0          -- cambio peligroso de prueba
WHERE id = 5;

-- Ver estado temporal
SELECT id, observaciones, valor_total
FROM compras
WHERE id IN (3, 4, 5);

-- Deshacer solo lo hecho DESPUÉS del savepoint (pasos 2, no el 1)
ROLLBACK TO SAVEPOINT despues_paso_1;

-- Confirmar lo anterior al savepoint
COMMIT;

-- Resultado final:
--   compra id=3 → observaciones = 'Paso 1 confirmado'  (guardado)
--   compra id=4 → sin cambios                          (revertido)
--   compra id=5 → sin cambios                          (revertido)

SELECT id, observaciones, valor_total
FROM compras
WHERE id IN (3, 4, 5);


-- -----------------------------------------------------------------------------
-- 12.4 SAVEPOINT múltiples — Varios puntos de control
-- -----------------------------------------------------------------------------

BEGIN;

UPDATE compras SET observaciones = 'Checkpoint A' WHERE id = 10;
SAVEPOINT checkpoint_a;

UPDATE compras SET observaciones = 'Checkpoint B' WHERE id = 11;
SAVEPOINT checkpoint_b;

UPDATE compras SET observaciones = 'Checkpoint C' WHERE id = 12;

-- Deshacer solo hasta checkpoint_b (id=12 revierte, id=10 y id=11 se mantienen)
ROLLBACK TO SAVEPOINT checkpoint_b;

COMMIT;

SELECT id, observaciones FROM compras WHERE id IN (10, 11, 12);


-- -----------------------------------------------------------------------------
-- 12.5 Transacción completa — Insertar compra + detalle (todo o nada)
-- -----------------------------------------------------------------------------
-- Caso real: si falla el detalle, la compra tampoco debe quedar huérfana.
-- Aquí usamos ROLLBACK al final para practicar sin dejar datos de prueba.

BEGIN;

-- Paso 1: insertar la compra
INSERT INTO compras (fecha, proveedor_id, valor_total, observaciones)
VALUES ('2024-12-15', 1, 250000, 'Compra de prueba - transacción');

-- Obtener el id generado por SERIAL (PostgreSQL)
-- currval solo funciona si hubo un INSERT previo en la misma sesión
SAVEPOINT compra_insertada;

INSERT INTO detalle_compra (compra_id, producto_id, cantidad, precio_unitario, subtotal)
VALUES (
    currval(pg_get_serial_sequence('compras', 'id')),
    1,          -- Tornillo hexagonal
    100,
    1250,
    125000
);

-- Verificar lo insertado (visible solo en esta transacción)
SELECT comp.id, comp.fecha, comp.valor_total, det.producto_id, det.subtotal
FROM compras comp
INNER JOIN detalle_compra det ON det.compra_id = comp.id
WHERE comp.observaciones = 'Compra de prueba - transacción';

-- Practicar sin guardar: deshacer todo
ROLLBACK;

-- Si quisieras GUARDAR la compra de prueba, usarías COMMIT en lugar de ROLLBACK:
-- COMMIT;


-- -----------------------------------------------------------------------------
-- 12.6 Simular error y recuperación con SAVEPOINT
-- -----------------------------------------------------------------------------
-- Escenario: registramos un ingreso de inventario, pero detectamos un error
-- en un segundo movimiento y revertimos solo ese segundo paso.

BEGIN;

SAVEPOINT inicio_movimientos;

-- Movimiento 1: ingreso correcto
INSERT INTO movimientos_inventario (detalle_compra_id, bodega_id, tipo, cantidad, stock_actual)
VALUES (1, 1, 'ingreso', 50, 100);

SAVEPOINT despues_movimiento_1;

-- Movimiento 2: simulamos un error (cantidad negativa violaría lógica de negocio)
-- En la práctica detectarías el error en la aplicación antes de insertar.
INSERT INTO movimientos_inventario (detalle_compra_id, bodega_id, tipo, cantidad, stock_actual)
VALUES (2, 2, 'egreso', -10, 0);   -- dato inválido de ejemplo

-- Si detectamos el error, revertimos solo el movimiento 2:
ROLLBACK TO SAVEPOINT despues_movimiento_1;

-- Confirmar el movimiento 1
COMMIT;

-- Limpiar el movimiento de prueba del ejemplo 12.6 (ejecutar aparte si hiciste COMMIT):
-- DELETE FROM movimientos_inventario WHERE detalle_compra_id = 1 AND cantidad = 50 AND stock_actual = 100;


-- -----------------------------------------------------------------------------
-- 12.7 Transacción que falla — ROLLBACK automático implícito
-- -----------------------------------------------------------------------------
-- Si una sentencia falla dentro de un bloque, PostgreSQL aborta la transacción
-- y debes hacer ROLLBACK antes de continuar.
--
-- Ejemplo: violar una FK (producto_id inexistente)

BEGIN;

INSERT INTO compras (fecha, proveedor_id, valor_total)
VALUES ('2024-12-20', 1, 500000);

SAVEPOINT antes_detalle_invalido;

-- Esto FALLA: producto_id = 9999 no existe → error de FK
-- INSERT INTO detalle_compra (compra_id, producto_id, cantidad, precio_unitario, subtotal)
-- VALUES (currval(pg_get_serial_sequence('compras', 'id')), 9999, 1, 1000, 1000);

-- Ante el error, debes hacer ROLLBACK completo:
ROLLBACK;

-- Lección: diseña transacciones para que si una parte falla,
-- ROLLBACK deshaga todo y la base quede consistente.


-- -----------------------------------------------------------------------------
-- 12.8 Usar una vista dentro de una transacción de lectura
-- -----------------------------------------------------------------------------
-- Las vistas son solo lectura por defecto (salvo vistas actualizables).
-- Puedes consultarlas dentro de BEGIN...COMMIT para reportes consistentes.

BEGIN;

SELECT proveedor, monto_total
FROM v_resumen_compras_proveedor
WHERE monto_total > 10000000
ORDER BY monto_total DESC;

COMMIT;   -- En lecturas puras, COMMIT no cambia datos; cierra la transacción


-- #############################################################################
-- NIVEL 13: ALTER TABLE — Modificar la estructura de tablas (DDL)
-- #############################################################################
-- ALTER TABLE permite cambiar el esquema SIN borrar los datos (en la mayoría
-- de casos). Es el complemento de CREATE TABLE (crear) y DROP TABLE (eliminar).
--
-- Comandos más usados:
--   ADD COLUMN          → agregar columna nueva
--   DROP COLUMN         → eliminar columna
--   RENAME COLUMN       → renombrar columna
--   ALTER COLUMN ... TYPE → cambiar tipo de dato
--   SET DEFAULT         → valor por defecto al insertar
--   SET NOT NULL        → obligar que la columna tenga valor
--   ADD CONSTRAINT      → agregar regla (UNIQUE, CHECK, FK...)
--   DROP CONSTRAINT     → quitar una regla
--   RENAME TO           → renombrar la tabla completa
--
-- IMPORTANTE:
--   - En PostgreSQL, ALTER dentro de BEGIN...ROLLBACK se puede deshacer
--   - Los ejemplos con ROLLBACK son seguros para practicar
--   - Los que usan COMMIT modifican el esquema de forma permanente
--   - Al final (13.12) hay scripts para revertir cambios de práctica


-- -----------------------------------------------------------------------------
-- 13.1 Ver la estructura actual de una tabla
-- -----------------------------------------------------------------------------
-- Antes de alterar, siempre revisa cómo está definida la tabla.

-- En psql:
--   \d proveedores

-- En SQL estándar (PostgreSQL):
SELECT
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'proveedores'
ORDER BY ordinal_position;


-- -----------------------------------------------------------------------------
-- 13.2 ADD COLUMN — Agregar una columna nueva
-- -----------------------------------------------------------------------------
-- Sintaxis: ALTER TABLE tabla ADD COLUMN nombre tipo [restricciones];
--
-- La columna nueva queda NULL en todas las filas existentes (salvo DEFAULT).

BEGIN;

ALTER TABLE proveedores
ADD COLUMN contacto VARCHAR(100);

-- Verificar:
SELECT id, nombre, contacto
FROM proveedores
LIMIT 5;

ROLLBACK;   -- Deshace el ADD COLUMN (práctica segura)


-- Con valor por defecto (las filas existentes también reciben el default):
BEGIN;

ALTER TABLE bodegas
ADD COLUMN activa BOOLEAN NOT NULL DEFAULT TRUE;

SELECT id, nombre, activa FROM bodegas;

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 13.3 DROP COLUMN — Eliminar una columna
-- -----------------------------------------------------------------------------
-- CUIDADO: se pierden los datos de esa columna de forma permanente.
-- No se puede eliminar una columna usada por vistas, FK u otros objetos.

BEGIN;

-- Primero agregamos una columna de prueba para poder eliminarla
ALTER TABLE productos ADD COLUMN nota_prueba VARCHAR(50);

ALTER TABLE productos
DROP COLUMN nota_prueba;

ROLLBACK;


-- Eliminar varias columnas en un solo ALTER:
-- ALTER TABLE tabla DROP COLUMN col1, DROP COLUMN col2;


-- -----------------------------------------------------------------------------
-- 13.4 RENAME COLUMN — Renombrar una columna
-- -----------------------------------------------------------------------------
-- Sintaxis: ALTER TABLE tabla RENAME COLUMN viejo TO nuevo;
-- Los datos no se pierden; solo cambia el nombre.

BEGIN;

ALTER TABLE compras
RENAME COLUMN observaciones TO notas;

-- Ahora debes usar "notas" en lugar de "observaciones":
SELECT id, fecha, notas FROM compras LIMIT 3;

-- Revertir el nombre dentro de la transacción:
ALTER TABLE compras
RENAME COLUMN notas TO observaciones;

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 13.5 ALTER COLUMN TYPE — Cambiar el tipo de dato
-- -----------------------------------------------------------------------------
-- PostgreSQL intenta convertir los datos existentes al nuevo tipo.
-- Si la conversión no es posible, el ALTER falla.

BEGIN;

-- Ejemplo seguro: ampliar VARCHAR (100 → 150)
ALTER TABLE proveedores
ALTER COLUMN nombre TYPE VARCHAR(150);

-- Cambiar con conversión explícita (casting):
-- ALTER TABLE compras
-- ALTER COLUMN valor_total TYPE NUMERIC(12, 2);

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 13.6 SET DEFAULT y DROP DEFAULT — Valor por defecto
-- -----------------------------------------------------------------------------
-- DEFAULT solo aplica a INSERTs futuros; no modifica filas existentes.

BEGIN;

ALTER TABLE compras
ALTER COLUMN observaciones SET DEFAULT 'Sin observación';

-- Ver el default definido:
SELECT column_name, column_default
FROM information_schema.columns
WHERE table_name = 'compras' AND column_name = 'observaciones';

-- Quitar el default:
ALTER TABLE compras
ALTER COLUMN observaciones DROP DEFAULT;

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 13.7 SET NOT NULL y DROP NOT NULL — Obligatoriedad de datos
-- -----------------------------------------------------------------------------
-- SET NOT NULL falla si ya hay filas con NULL en esa columna.
-- Primero actualiza los NULL, luego aplica NOT NULL.

BEGIN;

-- Paso 1: llenar NULLs existentes (compras tiene fechas NULL en el dataset)
UPDATE compras
SET fecha = CURRENT_DATE
WHERE fecha IS NULL;

-- Paso 2: ahora sí se puede exigir NOT NULL
ALTER TABLE compras
ALTER COLUMN fecha SET NOT NULL;

-- Para permitir NULL de nuevo:
ALTER TABLE compras
ALTER COLUMN fecha DROP NOT NULL;

ROLLBACK;   -- Revierte UPDATE y ALTER


-- -----------------------------------------------------------------------------
-- 13.8 ADD CONSTRAINT — Agregar reglas a la tabla
-- -----------------------------------------------------------------------------
-- Tipos comunes: UNIQUE, CHECK, PRIMARY KEY, FOREIGN KEY

BEGIN;

-- UNIQUE: ningún valor repetido en la columna
ALTER TABLE bodegas
ADD CONSTRAINT uq_bodegas_nombre UNIQUE (nombre);

-- CHECK: validar que un valor cumpla una condición
ALTER TABLE detalle_compra
ADD CONSTRAINT chk_cantidad_positiva CHECK (cantidad > 0);

-- Probar que el CHECK funciona (esto DEBERÍA fallar):
-- INSERT INTO detalle_compra (compra_id, producto_id, cantidad, precio_unitario, subtotal)
-- VALUES (1, 1, -5, 1000, -5000);

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 13.9 ADD FOREIGN KEY — Relación entre tablas (después de crear tablas)
-- -----------------------------------------------------------------------------
-- Útil cuando creaste tablas sin FK y quieres agregarla después.

BEGIN;

-- Tabla temporal de ejemplo para practicar FK
CREATE TABLE audit_log (
    id SERIAL PRIMARY KEY,
    compra_id INT NOT NULL,
    accion VARCHAR(50) NOT NULL,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE audit_log
ADD CONSTRAINT fk_audit_compra
FOREIGN KEY (compra_id) REFERENCES compras(id) ON DELETE RESTRICT;

-- Verificar constraints de la tabla:
SELECT conname AS constraint_name, contype AS tipo
FROM pg_constraint
WHERE conrelid = 'audit_log'::regclass;

ROLLBACK;   -- También elimina la tabla audit_log creada en este bloque


-- -----------------------------------------------------------------------------
-- 13.10 DROP CONSTRAINT — Eliminar una regla
-- -----------------------------------------------------------------------------
-- Necesitas el NOMBRE del constraint (no el nombre de la columna).

BEGIN;

ALTER TABLE detalle_compra
ADD CONSTRAINT chk_precio_positivo CHECK (precio_unitario > 0);

-- Listar constraints de una tabla:
SELECT conname
FROM pg_constraint
WHERE conrelid = 'detalle_compra'::regclass;

ALTER TABLE detalle_compra
DROP CONSTRAINT chk_precio_positivo;

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 13.11 RENAME TABLE — Renombrar una tabla completa
-- -----------------------------------------------------------------------------
-- Los datos y relaciones se mantienen; solo cambia el nombre del objeto.

BEGIN;

ALTER TABLE categorias RENAME TO categorias_producto;

SELECT * FROM categorias_producto LIMIT 3;

ALTER TABLE categorias_producto RENAME TO categorias;

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 13.12 Ejemplo real — Agregar fecha_movimiento a movimientos_inventario
-- -----------------------------------------------------------------------------
-- El Excel trae fecha_movimiento pero db.sql no la incluyó.
-- Este es un caso típico de evolución del esquema con ALTER.

BEGIN;

ALTER TABLE movimientos_inventario
ADD COLUMN fecha_movimiento DATE;

-- Poblar la columna nueva con la fecha de la compra relacionada
UPDATE movimientos_inventario mov
SET fecha_movimiento = comp.fecha
FROM detalle_compra det
INNER JOIN compras comp ON comp.id = det.compra_id
WHERE det.id = mov.detalle_compra_id
  AND comp.fecha IS NOT NULL;

-- Verificar
SELECT
    mov.id,
    mov.tipo,
    mov.cantidad,
    mov.fecha_movimiento,
    comp.fecha AS fecha_compra
FROM movimientos_inventario mov
INNER JOIN detalle_compra det ON det.id = mov.detalle_compra_id
INNER JOIN compras comp ON comp.id = det.compra_id
LIMIT 5;

-- Practicar sin guardar:
ROLLBACK;

-- Si quisieras aplicar el cambio de forma permanente, usa COMMIT:
-- COMMIT;


-- -----------------------------------------------------------------------------
-- 13.13 Combinar varios ALTER en una transacción
-- -----------------------------------------------------------------------------
-- Puedes encadenar cambios relacionados; si algo falla, ROLLBACK deshace todo.

BEGIN;

ALTER TABLE proveedores
    ADD COLUMN sitio_web VARCHAR(200),
    ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE;

ALTER TABLE proveedores
    ADD CONSTRAINT chk_sitio_web CHECK (sitio_web IS NULL OR sitio_web LIKE 'http%');

SELECT id, nombre, sitio_web, activo FROM proveedores LIMIT 3;

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 13.14 Limpieza — Revertir cambios si ejecutaste COMMIT por error
-- -----------------------------------------------------------------------------
-- Ejecuta solo si aplicaste cambios de práctica y quieres dejar el esquema
-- como en db.sql original.

-- ALTER TABLE movimientos_inventario DROP COLUMN IF EXISTS fecha_movimiento;
-- ALTER TABLE proveedores DROP COLUMN IF EXISTS contacto;
-- ALTER TABLE proveedores DROP COLUMN IF EXISTS sitio_web;
-- ALTER TABLE proveedores DROP COLUMN IF EXISTS activo;
-- ALTER TABLE bodegas DROP COLUMN IF EXISTS activa;


-- #############################################################################
-- NIVEL 14: ÍNDICES (INDEX) — Optimizar el rendimiento de consultas
-- #############################################################################
-- Un ÍNDICE es una estructura auxiliar (como el índice de un libro) que permite
-- a PostgreSQL encontrar filas más rápido sin recorrer toda la tabla (seq scan).
--
-- Cuándo crear índices:
--   - Columnas usadas frecuentemente en WHERE, JOIN, ORDER BY
--   - Claves foráneas con muchas consultas
--   - Columnas con UNIQUE (además de la restricción)
--
-- Cuándo NO abusar:
--   - Tablas muy pequeñas (el seq scan ya es rápido)
--   - Columnas que cambian constantemente (cada INSERT/UPDATE mantiene el índice)
--   - Demasiados índices en una tabla (ralentizan escrituras)
--
-- Comandos principales:
--   CREATE INDEX nombre ON tabla (columna);
--   CREATE UNIQUE INDEX ...
--   DROP INDEX nombre;
--   EXPLAIN / EXPLAIN ANALYZE  → ver si PostgreSQL usa el índice
--
-- Nota: PRIMARY KEY y UNIQUE crean índices automáticamente en PostgreSQL.


-- -----------------------------------------------------------------------------
-- 14.1 Ver índices existentes en una tabla
-- -----------------------------------------------------------------------------
-- Las PK y UNIQUE ya tienen índice. Lista todos los de la tabla compras:

SELECT
    indexname AS nombre_indice,
    indexdef  AS definicion
FROM pg_indexes
WHERE tablename = 'compras'
  AND schemaname = 'public';

-- En psql también: \d compras


-- -----------------------------------------------------------------------------
-- 14.2 CREATE INDEX — Índice simple (B-tree, el predeterminado)
-- -----------------------------------------------------------------------------
-- Mejora búsquedas por proveedor_id en compras (JOINs y WHERE frecuentes).

BEGIN;

CREATE INDEX idx_compras_proveedor_id
ON compras (proveedor_id);

-- Verificar que se creó:
SELECT indexname FROM pg_indexes
WHERE tablename = 'compras' AND indexname = 'idx_compras_proveedor_id';

ROLLBACK;   -- Práctica segura; quita el índice al deshacer


-- -----------------------------------------------------------------------------
-- 14.3 EXPLAIN — ¿PostgreSQL usa el índice?
-- -----------------------------------------------------------------------------
-- EXPLAIN muestra el plan de ejecución (sin ejecutar la consulta).
-- EXPLAIN ANALYZE ejecuta la consulta y muestra tiempos reales.

-- Sin índice en proveedor_id (típico en tablas pequeñas: Seq Scan igual es rápido)
EXPLAIN
SELECT * FROM compras WHERE proveedor_id = 1;

-- Crear índice y comparar (ejecutar con COMMIT si quieres conservarlo):
BEGIN;
CREATE INDEX idx_compras_proveedor_id ON compras (proveedor_id);

EXPLAIN ANALYZE
SELECT * FROM compras WHERE proveedor_id = 1;

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 14.4 Índice en clave foránea — detalle_compra.compra_id
-- -----------------------------------------------------------------------------
-- Las FK se consultan mucho en JOINs; un índice acelera:
--   compras JOIN detalle_compra ON detalle_compra.compra_id = compras.id

BEGIN;

CREATE INDEX idx_detalle_compra_id
ON detalle_compra (compra_id);

CREATE INDEX idx_detalle_producto_id
ON detalle_compra (producto_id);

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 14.5 CREATE UNIQUE INDEX — Garantizar unicidad (además de acelerar)
-- -----------------------------------------------------------------------------
-- Similar a UNIQUE constraint, pero como índice explícito.
-- Útil si quieres unicidad solo en un subconjunto (ver índice parcial 14.7).

BEGIN;

-- Ejemplo: asegurar que no haya dos bodegas con el mismo nombre
CREATE UNIQUE INDEX idx_bodegas_nombre_unico
ON bodegas (nombre);

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 14.6 Índice compuesto — Varias columnas en un solo índice
-- -----------------------------------------------------------------------------
-- Óptimo cuando filtras por varias columnas juntas (ej: proveedor + fecha).

BEGIN;

CREATE INDEX idx_compras_proveedor_fecha
ON compras (proveedor_id, fecha);

-- Aprovecha consultas como:
EXPLAIN
SELECT * FROM compras
WHERE proveedor_id = 1
  AND fecha >= '2024-01-01';

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 14.7 Índice parcial — Solo indexar filas que cumplen una condición
-- -----------------------------------------------------------------------------
-- Más pequeño y eficiente cuando solo consultas un subconjunto de datos.

BEGIN;

-- Solo compras con observaciones (las que tienen notas para auditoría)
CREATE INDEX idx_compras_con_observaciones
ON compras (proveedor_id)
WHERE observaciones IS NOT NULL;

EXPLAIN
SELECT * FROM compras
WHERE observaciones IS NOT NULL
  AND proveedor_id = 4;

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 14.8 Índice en expresión — Columnas calculadas
-- -----------------------------------------------------------------------------
-- Indexar el resultado de una función (ej: búsqueda sin importar mayúsculas).

BEGIN;

CREATE INDEX idx_proveedores_nombre_lower
ON proveedores (LOWER(nombre));

-- Aprovecha:
EXPLAIN
SELECT * FROM proveedores
WHERE LOWER(nombre) = LOWER('Ferretería Torres S.A.S.');

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 14.9 DROP INDEX — Eliminar un índice
-- -----------------------------------------------------------------------------
-- No borra datos de la tabla; solo la estructura de aceleración.

BEGIN;

CREATE INDEX idx_temp_compras_fecha ON compras (fecha);

DROP INDEX idx_temp_compras_fecha;

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 14.10 IF NOT EXISTS / IF EXISTS — Evitar errores al crear o borrar
-- -----------------------------------------------------------------------------

BEGIN;

CREATE INDEX IF NOT EXISTS idx_compras_valor_total
ON compras (valor_total);

DROP INDEX IF EXISTS idx_compras_valor_total;

ROLLBACK;


-- -----------------------------------------------------------------------------
-- 14.11 Reindexar — Mantenimiento cuando un índice se fragmenta
-- -----------------------------------------------------------------------------
-- En tablas con muchos UPDATE/DELETE, ocasionalmente conviene reconstruir.

-- REINDEX INDEX idx_compras_proveedor_id;   -- un índice
-- REINDEX TABLE compras;                     -- todos los índices de la tabla


-- -----------------------------------------------------------------------------
-- 14.12 Resumen práctico para simulacro_db
-- -----------------------------------------------------------------------------
-- Índices recomendados si el volumen de datos crece:
--
--   compras(proveedor_id)
--   compras(fecha)
--   detalle_compra(compra_id)
--   detalle_compra(producto_id)
--   movimientos_inventario(detalle_compra_id)
--   movimientos_inventario(bodega_id)
--   proveedores(ciudad_id)
--
-- En este simulacro (80 compras, 8 productos) la diferencia es mínima;
-- el valor pedagógico está en entender EXPLAIN y cuándo diseñar índices.


-- -----------------------------------------------------------------------------
-- 14.13 Limpieza — Eliminar índices de práctica si usaste COMMIT
-- -----------------------------------------------------------------------------

-- DROP INDEX IF EXISTS idx_compras_proveedor_id;
-- DROP INDEX IF EXISTS idx_detalle_compra_id;
-- DROP INDEX IF EXISTS idx_detalle_producto_id;
-- DROP INDEX IF EXISTS idx_compras_proveedor_fecha;
-- DROP INDEX IF EXISTS idx_compras_con_observaciones;
-- DROP INDEX IF EXISTS idx_proveedores_nombre_lower;
-- DROP INDEX IF EXISTS idx_compras_valor_total;
-- DROP INDEX IF EXISTS idx_bodegas_nombre_unico;


-- =============================================================================
-- FIN — Resumen de lo aprendido
-- =============================================================================
-- Nivel 1 : SELECT, ORDER BY, LIMIT
-- Nivel 2 : WHERE, AND/OR, IN, BETWEEN, LIKE, NULL
-- Nivel 3 : INNER JOIN, LEFT JOIN, joins múltiples
-- Nivel 4 : COUNT, SUM, AVG, GROUP BY, HAVING
-- Nivel 5 : Subconsultas en WHERE y FROM
-- Nivel 6 : CASE WHEN
-- Nivel 7 : CTE (WITH)
-- Nivel 8 : Window functions (RANK, SUM OVER, PARTITION BY)
-- Nivel 9 : Consultas de negocio (inventario, bodegas)
-- Nivel 10: EXISTS, UNION, INTERSECT, EXCEPT, fechas, auditoría, reportes
-- Nivel 11: VISTAS (CREATE VIEW, OR REPLACE, DROP, consultas reutilizables)
-- Nivel 12: TRANSACCIONES (BEGIN, COMMIT, ROLLBACK, SAVEPOINT)
-- Nivel 13: ALTER TABLE (ADD/DROP/RENAME COLUMN, CONSTRAINTS, TYPES, DEFAULT)
-- Nivel 14: INDEX (CREATE, DROP, EXPLAIN, compuestos, parciales, UNIQUE)
-- =============================================================================
