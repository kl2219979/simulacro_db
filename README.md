# simulacro_db

Proyecto de simulacro para practicar **PostgreSQL** con un caso de negocio real: gestión de compras, proveedores, productos, bodegas e inventario de la empresa **RiwiSupply**.

Los datos provienen de `Dataset_RiwiSupply_SUCIO.xlsx`, normalizados en un esquema relacional con claves foráneas.

---

## Tabla de contenidos

1. [Requisitos](#requisitos)
2. [Inicio rápido](#inicio-rápido)
3. [Estructura del proyecto](#estructura-del-proyecto)
4. [Modelo de datos](#modelo-de-datos)
5. [Descripción de tablas](#descripción-de-tablas)
6. [Archivos SQL](#archivos-sql)
7. [Mapeo Excel → base de datos](#mapeo-excel--base-de-datos)
8. [Conexión](#conexión)
9. [Reiniciar desde cero](#reiniciar-desde-cero)
10. [Solución de problemas](#solución-de-problemas)
11. [Notas importantes](#notas-importantes)

---

## Requisitos

| Herramienta | Uso |
|-------------|-----|
| [Docker](https://www.docker.com/) + Docker Compose | Ejecutar PostgreSQL 17 |
| pgAdmin, DBeaver, DataGrip o `psql` | Ejecutar scripts y consultas |
| Python + `openpyxl` *(opcional)* | Regenerar `insert.sql` desde el Excel |

---

## Inicio rápido

### Opción A — Paso a paso

```bash
# 1. Clonar o entrar al proyecto
cd simulacro_db

# 2. Levantar PostgreSQL
docker compose up -d

# 3. Crear tablas
psql -h localhost -p 5488 -U admin -d simulacro_db -f db.sql

# 4. Cargar datos
psql -h localhost -p 5488 -U admin -d simulacro_db -f insert.sql

# 5. Practicar (abrir consultas.sql y ejecutar por secciones)
```

### Opción B — Todo en una línea

```bash
docker compose up -d && \
psql -h localhost -p 5488 -U admin -d simulacro_db -f db.sql && \
psql -h localhost -p 5488 -U admin -d simulacro_db -f insert.sql
```

### Credenciales de conexión

| Parámetro | Valor |
|-----------|-------|
| Host | `localhost` |
| Puerto | `5488` |
| Base de datos | `simulacro_db` |
| Usuario | `admin` |
| Contraseña | `admin123` |

---

## Estructura del proyecto

```
simulacro_db/
├── docker-compose.yml              # PostgreSQL 17 en Docker (documentado)
├── db.sql                          # DDL: creación de las 11 tablas
├── insert.sql                      # DML: carga de datos desde el Excel
├── consultas.sql                   # Guía SQL nivel 1–14 (básico → avanzado)
├── conceptos.sql                   # Referencia: DQL, DML, DDL, DCL, TCL
├── DCL.sql                         # Práctica: roles, GRANT, REVOKE
├── Dataset_RiwiSupply_SUCIO.xlsx   # Dataset original con hojas normalizadas
└── README.mb                       # Documentación del proyecto (este archivo)
```

### Orden de ejecución obligatorio

```
docker-compose.yml  →  db.sql  →  insert.sql  →  consultas.sql
     (infra)           (tablas)    (datos)         (práctica)
```

---

## Modelo de datos

```
paises
  └── ciudades
        ├── bodegas ──────────────────────────────┐
        └── proveedores                           │
              └── compras                         │
                    └── detalle_compra            │
                          ├── productos           │
                          │     ↑ subcategorias   │
                          │           ↑ categorias│
                          │     ↑ unidades_medida │
                          └── movimientos_inventario
                                    └── bodegas ──┘
```

---

## Descripción de tablas

| Tabla | Descripción | Registros | Depende de |
|-------|-------------|-----------|------------|
| `paises` | Países | 1 | — |
| `ciudades` | Ciudades por país | 5 | paises |
| `categorias` | Categorías de producto | 10 | — |
| `subcategorias` | Subcategorías | 8 | categorias |
| `unidades_medida` | Unidades (bto, gal, m, und…) | 6 | — |
| `productos` | Catálogo de productos | 8 | subcategorias, unidades_medida |
| `bodegas` | Almacenes con responsable | 4 | ciudades |
| `proveedores` | Proveedores con NIT y contacto | 6 | ciudades |
| `compras` | Cabecera de compras | 80 | proveedores |
| `detalle_compra` | Líneas de producto por compra | 80 | compras, productos |
| `movimientos_inventario` | Ingresos/egresos por bodega | 80 | detalle_compra, bodegas |

---

## Archivos SQL

### `db.sql` — Esquema (DDL)

- Crea las **11 tablas** en orden de dependencias FK
- Claves primarias `SERIAL` (autoincrementales)
- Claves foráneas con `ON DELETE RESTRICT`
- `CHECK` en `movimientos_inventario.tipo`: solo `'ingreso'` o `'egreso'`
- Cada tabla documentada con columnas y relaciones en comentarios

### `insert.sql` — Datos (DML)

- **Un INSERT por tabla** (formato bulk con múltiples `VALUES`)
- IDs secuenciales desde **1** en todas las tablas
- Productos renumerados: Excel `101–108` → BD `1–8`
- Movimientos: `Entrada` → `ingreso`, `Salida` → `egreso`
- Envuelto en `BEGIN` / `COMMIT`

### `consultas.sql` — Aprendizaje

| Nivel | Tema | Modifica datos |
|-------|------|----------------|
| 1 | SELECT, ORDER BY, LIMIT | No |
| 2 | WHERE, filtros, NULL | No |
| 3 | JOINs | No |
| 4 | Agregaciones, GROUP BY, HAVING | No |
| 5 | Subconsultas | No |
| 6 | CASE WHEN | No |
| 7 | CTE (WITH) | No |
| 8 | Window functions | No |
| 9 | Consultas de inventario | No |
| 10 | EXISTS, UNION, INTERSECT, EXCEPT, fechas, auditoría | No |
| 11 | Vistas (CREATE VIEW) | Crea vistas |
| 12 | Transacciones (COMMIT, ROLLBACK, SAVEPOINT) | Algunas secciones sí |
| 13 | ALTER TABLE (modificar esquema) | Algunas secciones sí |
| 14 | INDEX (optimización de consultas) | Algunas secciones sí |

### `conceptos.sql` — Referencia teórica

Explica de forma didáctica las **5 categorías de comandos SQL**:

| Categoría | Significado | Comandos clave | Archivo relacionado |
|-----------|-------------|----------------|---------------------|
| DQL | Consultar datos | `SELECT` | consultas.sql |
| DML | Manipular datos | `INSERT`, `UPDATE`, `DELETE` | insert.sql |
| DDL | Definir estructura | `CREATE`, `ALTER`, `DROP` | db.sql |
| DCL | Control de permisos | `GRANT`, `REVOKE` | DCL.sql |
| TCL | Control de transacciones | `BEGIN`, `COMMIT`, `ROLLBACK` | insert.sql, consultas.sql |

Es un archivo de **lectura**; no es necesario ejecutarlo completo.

### `DCL.sql` — Control de permisos (práctica)

Ejemplos ejecutables de `CREATE ROLE`, `GRANT`, `REVOKE` con tres perfiles:

| Rol | Permisos |
|-----|----------|
| `lector_reportes` | Solo `SELECT` en tablas de reportes |
| `app_compras` | `SELECT/INSERT/UPDATE` en compras e inventario |
| `auditor` | `SELECT` en todas las tablas |

Incluye verificación con `has_table_privilege` y sección de limpieza al final.

---

## Mapeo Excel → base de datos

Fuente: hojas **normalizadas** del Excel (no la hoja sucia `Dataset_RiwiSupply`).

| Hoja Excel | Tabla SQL | Notas |
|------------|-----------|-------|
| paises | paises | Directo |
| ciudades | ciudades | Directo |
| categorias | categorias | Directo |
| subcategorias | subcategorias | Directo |
| unidades_de_medida | unidades_medida | Directo |
| bodegas | bodegas | Columnas renombradas |
| proveedores | proveedores | Columnas renombradas |
| productos | productos | IDs 101–108 → 1–8 |
| compras | compras | `id_registro` → `id` |
| detalles_compras | detalle_compra | `valor_linea` → `subtotal` |
| movimientos_inventario | movimientos_inventario | Entrada/Salida → ingreso/egreso |

Las inconsistencias del dataset original están documentadas en la hoja `Leyenda_Inconsistencias` del Excel.

---

## Conexión

### psql (terminal)

```bash
psql -h localhost -p 5488 -U admin -d simulacro_db
```

Comandos útiles:

```sql
\dt                              -- listar tablas
\d compras                       -- estructura de una tabla
\i db.sql                        -- ejecutar un archivo
SELECT COUNT(*) FROM compras;    -- verificar datos cargados
```

### pgAdmin / DBeaver

1. Nueva conexión → PostgreSQL
2. Host `localhost`, Puerto `5488`
3. Database `simulacro_db`, User `admin`, Password `admin123`
4. Ejecutar scripts en orden: `db.sql` → `insert.sql` → `consultas.sql`

---

## Reiniciar desde cero

Si necesitas borrar todo y volver a cargar:

```bash
docker compose down -v          # elimina volumen con datos
docker compose up -d
psql -h localhost -p 5488 -U admin -d simulacro_db -f db.sql
psql -h localhost -p 5488 -U admin -d simulacro_db -f insert.sql
```

O sin borrar el volumen, solo las tablas:

```sql
DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
-- Luego ejecutar db.sql e insert.sql
```

---

## Solución de problemas

| Error | Causa probable | Solución |
|-------|----------------|----------|
| `relation "compras" does not exist` | No ejecutaste `db.sql` | Ejecutar `db.sql` primero |
| `duplicate key value violates unique constraint` | Datos ya cargados | Reiniciar esquema (ver arriba) |
| `connection refused` puerto 5488 | Docker no está corriendo | `docker compose up -d` |
| FK violation al insertar | Orden incorrecto en `insert.sql` | Usar el `insert.sql` del proyecto |
| `database "simulacro_db" does not exist` | Contenedor no iniciado | `docker compose up -d` y esperar unos segundos |
| Vistas duplicadas en consultas.sql | Re-ejecutaste nivel 11 | Usar `CREATE OR REPLACE VIEW` (ya incluido) o `DROP VIEW` |

---

## Notas importantes

- **PostgreSQL puro**: el proyecto usa sintaxis de PostgreSQL 17, no MySQL.
- **Transacciones, ALTER e índices**: en `consultas.sql`, niveles 12–14, los bloques con `COMMIT` modifican datos, esquema o crean índices. Los que terminan en `ROLLBACK` son seguros para practicar.
- **Vistas**: el nivel 11 crea vistas (`v_proveedores_ciudad`, etc.). Elimínalas con los `DROP VIEW` comentados al final de esa sección si quieres limpiar.
- **Seguridad**: las credenciales (`admin`/`admin123`) son solo para desarrollo local. No usar en producción.

---

## Detener el entorno

```bash
docker compose down          # detener contenedor (datos persisten)
docker compose down -v       # detener y borrar volumen de datos
```
