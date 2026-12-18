-- ============================================================
-- Alfajorería — Tablas, 7 productos y 2 clientes de ejemplo (sin ventas, sin usuarios)
-- Coincide con persistencia/esquema_mysql.py del código Python.
-- Importar desde phpMyAdmin > pestaña "Importar".
-- ATENCIÓN: borra y vuelve a crear las tablas de la base `alfajoreria`.
-- ============================================================

SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS `alfajoreria` CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `alfajoreria`;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS pagos_rechazados;
DROP TABLE IF EXISTS pedido_historial;
DROP TABLE IF EXISTS pedido_detalles;
DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS clientes;
DROP TABLE IF EXISTS usuarios;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE clientes (
  seq        BIGINT       NOT NULL AUTO_INCREMENT,
  id         VARCHAR(40)  NOT NULL,
  nombre     VARCHAR(255) NOT NULL,
  telefono   VARCHAR(30)  NOT NULL,
  direccion  VARCHAR(255) NOT NULL,
  es_vip     TINYINT(1)   NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uq_clientes_seq (seq)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE productos (
  seq        BIGINT       NOT NULL AUTO_INCREMENT,
  codigo     VARCHAR(20)  NOT NULL,
  tipo       ENUM('alfajor','caja') NOT NULL,
  nombre     VARCHAR(255) NOT NULL,
  precio     INT UNSIGNED NOT NULL,
  stock      INT UNSIGNED NOT NULL DEFAULT 0,
  cobertura  VARCHAR(255) NULL,
  relleno    VARCHAR(255) NULL,
  unidades   INT UNSIGNED NULL,
  variedad   VARCHAR(255) NULL,
  PRIMARY KEY (codigo),
  UNIQUE KEY uq_productos_seq (seq)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE pedidos (
  seq               BIGINT       NOT NULL AUTO_INCREMENT,
  id                VARCHAR(40)  NOT NULL,
  cliente_id        VARCHAR(40)  NOT NULL,
  es_vip            TINYINT(1)   NOT NULL DEFAULT 0,
  estado            ENUM('CREADO','PAGADO','EN_PREPARACION','CANCELADO') NOT NULL DEFAULT 'CREADO',
  stock_descontado  TINYINT(1)   NOT NULL DEFAULT 0,
  stock_restituido  TINYINT(1)   NOT NULL DEFAULT 0,
  fecha             DATETIME     NULL,
  fecha_pago        DATETIME     NULL,
  pago_aprobado     TINYINT(1)   NULL,
  pago_referencia   VARCHAR(60)  NULL,
  pago_metodo       VARCHAR(40)  NULL,
  pago_monto        INT UNSIGNED NULL,
  pago_mensaje      VARCHAR(255) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_pedidos_seq (seq),
  KEY idx_pedidos_cliente (cliente_id),
  KEY idx_pedidos_estado (estado),
  CONSTRAINT fk_pedidos_cliente FOREIGN KEY (cliente_id) REFERENCES clientes (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE pedido_detalles (
  id               BIGINT       NOT NULL AUTO_INCREMENT,
  pedido_id        VARCHAR(40)  NOT NULL,
  orden            INT          NOT NULL,
  codigo_producto  VARCHAR(20)  NOT NULL,
  nombre           VARCHAR(255) NOT NULL,
  precio_unitario  INT UNSIGNED NOT NULL,
  cantidad         INT UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_detalle_orden (pedido_id, orden),
  KEY idx_detalle_producto (codigo_producto),
  CONSTRAINT fk_detalle_pedido FOREIGN KEY (pedido_id) REFERENCES pedidos (id) ON DELETE CASCADE,
  CONSTRAINT fk_detalle_producto FOREIGN KEY (codigo_producto) REFERENCES productos (codigo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE pedido_historial (
  id         BIGINT      NOT NULL AUTO_INCREMENT,
  pedido_id  VARCHAR(40) NOT NULL,
  orden      INT         NOT NULL,
  estado     ENUM('CREADO','PAGADO','EN_PREPARACION','CANCELADO') NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_historial_orden (pedido_id, orden),
  CONSTRAINT fk_historial_pedido FOREIGN KEY (pedido_id) REFERENCES pedidos (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE pagos_rechazados (
  id         BIGINT       NOT NULL AUTO_INCREMENT,
  pedido_id  VARCHAR(40)  NOT NULL,
  fecha      DATETIME     NOT NULL,
  metodo     VARCHAR(40)  NOT NULL,
  monto      INT UNSIGNED NOT NULL,
  mensaje    VARCHAR(255) NOT NULL,
  PRIMARY KEY (id),
  KEY idx_rechazos_pedido (pedido_id),
  CONSTRAINT fk_rechazos_pedido FOREIGN KEY (pedido_id) REFERENCES pedidos (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Productos
INSERT INTO productos (codigo, tipo, nombre, precio, stock, cobertura, relleno, unidades, variedad) VALUES
  ('ALF001', 'alfajor', 'Alfajor Pistacho', 1300, 50, 'Chocolate Semiamargo', 'Bon o Bon pistacho', NULL, NULL),
  ('ALF002', 'alfajor', 'Alfajor Bon o Bon', 1300, 50, 'Chocolate Semiamargo', 'Bon o Bon normal', NULL, NULL),
  ('ALF003', 'alfajor', 'Alfajor Orly', 800, 50, 'Chocolate Semiamargo', 'Chocolate blanco con frambuesa', NULL, NULL),
  ('ALF004', 'alfajor', 'Alfajor Oreo', 800, 50, 'Chocolate Semiamargo', 'Galleta Oreo', NULL, NULL),
  ('ALF005', 'alfajor', 'Alfajor Frambuesa', 800, 50, 'Chocolate Semiamargo', 'Salsa de frambuesa', NULL, NULL),
  ('ALF006', 'alfajor', 'Alfajor Vino', 800, 50, 'Chocolate Semiamargo', 'Salsa de vino', NULL, NULL),
  ('CAJ001', 'caja', 'Caja Clásica x6', 5500, 8, NULL, NULL, 6, 'Surtida');

-- Clientes
INSERT INTO clientes (id, nombre, telefono, direccion, es_vip) VALUES
  ('cli-677e7e0c', 'Camila Soto', '+56987654321', 'Av San Martin 456', 1),
  ('cli-e0394bdb', 'Andrés Rojas', '+56933334444', 'Los Aromos 45', 0);
