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
