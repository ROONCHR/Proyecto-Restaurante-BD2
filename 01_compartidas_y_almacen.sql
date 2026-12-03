-- ============================================================
-- Proyecto: Sistema de Restaurantes
-- Archivo : 01_compartidas_y_almacen.sql
-- Bloque 1: Tablas compartidas del sistema
-- Motor   : InnoDB | Charset: utf8mb4
-- ============================================================

CREATE DATABASE IF NOT EXISTS restaurante_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE restaurante_db;

-- ------------------------------------------------------------
-- Tabla: Roles
-- Define los roles o perfiles de acceso del sistema
-- ------------------------------------------------------------
CREATE TABLE Roles (
    id_rol  INT AUTO_INCREMENT PRIMARY KEY,
    nombre  VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Roles o perfiles de acceso del sistema';

-- ------------------------------------------------------------
-- Tabla: Usuarios
-- Usuarios que acceden al sistema, asociados a un rol
-- ------------------------------------------------------------
CREATE TABLE Usuarios (
    id_usuario    INT AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    id_rol        INT          NOT NULL,
    estado        TINYINT(1)   NOT NULL DEFAULT 1
                  COMMENT '1=activo, 0=inactivo',
    CONSTRAINT fk_usuarios_rol
        FOREIGN KEY (id_rol) REFERENCES Roles (id_rol)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Usuarios del sistema asociados a un rol';

-- ------------------------------------------------------------
-- Tabla: Clientes
-- Clientes del restaurante (personas naturales o jurídicas)
-- ------------------------------------------------------------
CREATE TABLE Clientes (
    id_cliente   INT AUTO_INCREMENT PRIMARY KEY,
    ruc_dni      VARCHAR(20)  NOT NULL UNIQUE,
    razon_social VARCHAR(150) NOT NULL,
    direccion    VARCHAR(200)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Clientes del restaurante';

-- ------------------------------------------------------------
-- Tabla: Monedas
-- Monedas utilizadas para los montos del sistema
-- ------------------------------------------------------------
CREATE TABLE Monedas (
    id_moneda INT AUTO_INCREMENT PRIMARY KEY,
    nombre    VARCHAR(50) NOT NULL,
    simbolo   VARCHAR(5)  NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Monedas para los montos del sistema';

-- ------------------------------------------------------------
-- Tabla: Parametros
-- Parámetros de configuración general del sistema
-- ------------------------------------------------------------
CREATE TABLE Parametros (
    id_parametro INT AUTO_INCREMENT PRIMARY KEY,
    clave        VARCHAR(50)  NOT NULL UNIQUE,
    valor        VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Parámetros de configuración general del sistema';

-- ============================================================
-- Bloque 2: Catálogo e Inventario
-- ============================================================

-- ------------------------------------------------------------
-- Tabla: Categorias
-- Clasifica los artículos como platos o insumos
-- ------------------------------------------------------------
CREATE TABLE Categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(100) NOT NULL,
    tipo         ENUM('PLATO', 'INSUMO') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Categorías de artículos (platos o insumos)';

-- ------------------------------------------------------------
-- Tabla: Almacenes
-- Almacenes físicos donde se resguarda el stock
-- ------------------------------------------------------------
CREATE TABLE Almacenes (
    id_almacen INT AUTO_INCREMENT PRIMARY KEY,
    nombre     VARCHAR(100) NOT NULL,
    ubicacion  VARCHAR(150)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Almacenes físicos del restaurante';

-- ------------------------------------------------------------
-- Tabla: Articulos
-- Catálogo de platos e insumos vendibles o consumibles
-- ------------------------------------------------------------
CREATE TABLE Articulos (
    id_articulo  INT AUTO_INCREMENT PRIMARY KEY,
    codigo       VARCHAR(50)   NOT NULL UNIQUE,
    nombre       VARCHAR(150)  NOT NULL,
    id_categoria INT           NOT NULL,
    precio_venta DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    afecto_igv   TINYINT(1)    NOT NULL DEFAULT 1
                 COMMENT '1=afecto a IGV, 0=inafecto',
    CONSTRAINT fk_articulos_categoria
        FOREIGN KEY (id_categoria) REFERENCES Categorias (id_categoria)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo de artículos (platos e insumos)';

-- ------------------------------------------------------------
-- Tabla: Stock
-- Existencias por artículo y almacén (una fila por combinación)
-- ------------------------------------------------------------
CREATE TABLE Stock (
    id_stock       INT AUTO_INCREMENT PRIMARY KEY,
    id_articulo    INT           NOT NULL,
    id_almacen     INT           NOT NULL,
    cantidad       DECIMAL(14,3) NOT NULL DEFAULT 0.000,
    costo_promedio DECIMAL(12,4) NOT NULL DEFAULT 0.0000,
    CONSTRAINT uk_stock_articulo_almacen
        UNIQUE (id_articulo, id_almacen),
    CONSTRAINT fk_stock_articulo
        FOREIGN KEY (id_articulo) REFERENCES Articulos (id_articulo)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_stock_almacen
        FOREIGN KEY (id_almacen) REFERENCES Almacenes (id_almacen)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Existencias de artículos por almacén';

-- ============================================================
-- Bloque 3: Recetas y Movimientos (Kardex)
-- ============================================================

-- ------------------------------------------------------------
-- Tabla: Recetas
-- Define los insumos y cantidades que componen cada plato
-- ------------------------------------------------------------
CREATE TABLE Recetas (
    id_receta          INT AUTO_INCREMENT PRIMARY KEY,
    id_articulo_plato  INT           NOT NULL,
    id_articulo_insumo INT           NOT NULL,
    cantidad           DECIMAL(14,3) NOT NULL,
    CONSTRAINT uk_recetas_plato_insumo
        UNIQUE (id_articulo_plato, id_articulo_insumo),
    CONSTRAINT fk_recetas_plato
        FOREIGN KEY (id_articulo_plato) REFERENCES Articulos (id_articulo)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_recetas_insumo
        FOREIGN KEY (id_articulo_insumo) REFERENCES Articulos (id_articulo)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Recetas: insumos que componen cada plato';

-- ------------------------------------------------------------
-- Tabla: Movimientos
-- Registra entradas, salidas y transferencias de inventario
-- ------------------------------------------------------------
CREATE TABLE Movimientos (
    id_movimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_articulo   INT           NOT NULL,
    id_almacen    INT           NOT NULL,
    tipo          ENUM('ENTRADA', 'SALIDA', 'TRANSFERENCIA') NOT NULL,
    cantidad      DECIMAL(14,3) NOT NULL,
    fecha         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    referencia    VARCHAR(150),
    CONSTRAINT fk_movimientos_articulo
        FOREIGN KEY (id_articulo) REFERENCES Articulos (id_articulo)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_movimientos_almacen
        FOREIGN KEY (id_almacen) REFERENCES Almacenes (id_almacen)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    INDEX idx_movimientos_fecha (fecha)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Movimientos de inventario (entradas, salidas y transferencias)';

-- ------------------------------------------------------------
-- Tabla: Kardex
-- Saldo y costo promedio resultante de cada movimiento
-- ------------------------------------------------------------
CREATE TABLE Kardex (
    id_kardex      INT AUTO_INCREMENT PRIMARY KEY,
    id_movimiento  INT           NOT NULL,
    saldo_anterior DECIMAL(14,3) NOT NULL DEFAULT 0.000,
    saldo_actual   DECIMAL(14,3) NOT NULL DEFAULT 0.000,
    costo_promedio DECIMAL(12,4) NOT NULL DEFAULT 0.0000,
    CONSTRAINT uk_kardex_movimiento
        UNIQUE (id_movimiento),
    CONSTRAINT fk_kardex_movimiento
        FOREIGN KEY (id_movimiento) REFERENCES Movimientos (id_movimiento)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Kardex: saldos y costo promedio por movimiento';

-- ============================================================
-- Bloque 4: Vistas de reportes
-- ============================================================

-- ------------------------------------------------------------
-- Vista: vw_Kardex_Valorado
-- Reporte histórico de movimientos valorizados
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_Kardex_Valorado AS
SELECT
    k.id_kardex,
    m.id_movimiento,
    m.fecha,
    m.tipo,
    a.codigo            AS codigo_articulo,
    a.nombre            AS articulo,
    al.nombre           AS almacen,
    m.cantidad          AS cantidad_movimiento,
    k.saldo_anterior,
    k.saldo_actual,
    k.costo_promedio,
    (m.cantidad * k.costo_promedio) AS valor_movimiento
FROM Kardex AS k
INNER JOIN Movimientos AS m
    ON m.id_movimiento = k.id_movimiento
INNER JOIN Articulos AS a
    ON a.id_articulo = m.id_articulo
INNER JOIN Almacenes AS al
    ON al.id_almacen = m.id_almacen;

-- ------------------------------------------------------------
-- Vista: vw_Costo_Receta
-- Costo estimado de cada plato según la receta y el stock
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_Costo_Receta AS
SELECT
    p.id_articulo,
    p.codigo,
    p.nombre        AS plato,
    SUM(r.cantidad * COALESCE(c.costo_promedio, 0)) AS costo_estimado
FROM Recetas AS r
INNER JOIN Articulos AS p
    ON p.id_articulo = r.id_articulo_plato
LEFT JOIN (
    SELECT id_articulo, MAX(costo_promedio) AS costo_promedio
    FROM Stock
    GROUP BY id_articulo
) AS c
    ON c.id_articulo = r.id_articulo_insumo
GROUP BY p.id_articulo, p.codigo, p.nombre;

-- ============================================================
-- Bloque 4: Datos de prueba
-- ============================================================

-- Roles
INSERT INTO Roles (nombre) VALUES
    ('Administrador'),
    ('Cajero'),
    ('Almacenero'),
    ('Cocina')
ON DUPLICATE KEY UPDATE nombre = VALUES(nombre);

-- Monedas
INSERT INTO Monedas (nombre, simbolo)
SELECT 'Sol Peruano', 'S/' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM Monedas WHERE nombre = 'Sol Peruano');

INSERT INTO Monedas (nombre, simbolo)
SELECT 'Dólar Estadounidense', '$' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM Monedas WHERE nombre = 'Dólar Estadounidense');

-- Categorías
INSERT INTO Categorias (nombre, tipo)
SELECT 'Platos de Fondo', 'PLATO' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM Categorias WHERE nombre = 'Platos de Fondo');

INSERT INTO Categorias (nombre, tipo)
SELECT 'Entradas', 'PLATO' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM Categorias WHERE nombre = 'Entradas');

INSERT INTO Categorias (nombre, tipo)
SELECT 'Carnes', 'INSUMO' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM Categorias WHERE nombre = 'Carnes');

INSERT INTO Categorias (nombre, tipo)
SELECT 'Verduras', 'INSUMO' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM Categorias WHERE nombre = 'Verduras');

-- Almacenes
INSERT INTO Almacenes (nombre, ubicacion)
SELECT 'Almacén Principal', 'Planta baja' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM Almacenes WHERE nombre = 'Almacén Principal');

INSERT INTO Almacenes (nombre, ubicacion)
SELECT 'Almacén Cocina', 'Área de cocina' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM Almacenes WHERE nombre = 'Almacén Cocina');

-- Variables de referencia
SET @cat_plato_fondo := (SELECT id_categoria FROM Categorias WHERE nombre = 'Platos de Fondo' LIMIT 1);
SET @cat_carnes      := (SELECT id_categoria FROM Categorias WHERE nombre = 'Carnes' LIMIT 1);
SET @cat_verduras    := (SELECT id_categoria FROM Categorias WHERE nombre = 'Verduras' LIMIT 1);
SET @alm_principal   := (SELECT id_almacen FROM Almacenes WHERE nombre = 'Almacén Principal' LIMIT 1);

-- Artículos
INSERT INTO Articulos (codigo, nombre, id_categoria, precio_venta, afecto_igv)
VALUES ('PLA-001', 'Lomo Saltado', @cat_plato_fondo, 24.00, 1)
ON DUPLICATE KEY UPDATE
    nombre = VALUES(nombre),
    id_categoria = VALUES(id_categoria),
    precio_venta = VALUES(precio_venta),
    afecto_igv = VALUES(afecto_igv);

INSERT INTO Articulos (codigo, nombre, id_categoria, precio_venta, afecto_igv)
VALUES ('INS-001', 'Carne de Res', @cat_carnes, 0.00, 0)
ON DUPLICATE KEY UPDATE
    nombre = VALUES(nombre),
    id_categoria = VALUES(id_categoria),
    precio_venta = VALUES(precio_venta),
    afecto_igv = VALUES(afecto_igv);

INSERT INTO Articulos (codigo, nombre, id_categoria, precio_venta, afecto_igv)
VALUES ('INS-002', 'Papa', @cat_verduras, 0.00, 0)
ON DUPLICATE KEY UPDATE
    nombre = VALUES(nombre),
    id_categoria = VALUES(id_categoria),
    precio_venta = VALUES(precio_venta),
    afecto_igv = VALUES(afecto_igv);

SET @id_lomo  := (SELECT id_articulo FROM Articulos WHERE codigo = 'PLA-001' LIMIT 1);
SET @id_carne := (SELECT id_articulo FROM Articulos WHERE codigo = 'INS-001' LIMIT 1);
SET @id_papa  := (SELECT id_articulo FROM Articulos WHERE codigo = 'INS-002' LIMIT 1);

-- Receta del Lomo Saltado (por porción)
INSERT INTO Recetas (id_articulo_plato, id_articulo_insumo, cantidad)
VALUES
    (@id_lomo, @id_carne, 0.150),
    (@id_lomo, @id_papa, 0.200)
ON DUPLICATE KEY UPDATE cantidad = VALUES(cantidad);

-- Stock inicial de insumos en el almacén principal
INSERT INTO Stock (id_articulo, id_almacen, cantidad, costo_promedio)
VALUES
    (@id_carne, @alm_principal, 10.000, 28.0000),
    (@id_papa, @alm_principal, 20.000, 3.5000)
ON DUPLICATE KEY UPDATE
    cantidad = VALUES(cantidad),
    costo_promedio = VALUES(costo_promedio);

-- ============================================================
-- Trigger: trg_descuento_receta
-- ============================================================
-- IMPORTANTE:
--   - Ejecutar SOLO después de que exista la tabla Comprobante_Detalle
--     (módulo de Ventas/Caja de Cristhian).
--   - Asume que Comprobante_Detalle tiene: id_articulo y id_almacen.
--     Ajusta esos nombres si el esquema real es diferente.
--   - Descuenta del Stock los insumos de la receta del plato vendido:
--       cantidad_insumo * NEW.cantidad
-- ============================================================
DELIMITER $$

CREATE TRIGGER trg_descuento_receta
AFTER INSERT ON Comprobante_Detalle
FOR EACH ROW
BEGIN
    UPDATE Stock AS s
    INNER JOIN Recetas AS r
        ON r.id_articulo_insumo = s.id_articulo
    SET s.cantidad = s.cantidad - (r.cantidad * NEW.cantidad)
    WHERE r.id_articulo_plato = NEW.id_articulo
      AND s.id_almacen = NEW.id_almacen;
END$$

DELIMITER ;
