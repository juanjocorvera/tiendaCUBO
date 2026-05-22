-- Script SQL para MySQL: esquema de base de datos para AbarrotesPro
-- Crea la base de datos, tablas y datos iniciales

CREATE DATABASE IF NOT EXISTS `abarrotes_db`
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_spanish_ci;
USE `abarrotes_db`;

-- Tabla de usuarios / personal
DROP TABLE IF EXISTS `usuarios`;
CREATE TABLE `usuarios` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(120) NOT NULL,
  `usuario` VARCHAR(60) NOT NULL UNIQUE,
  `password` VARCHAR(255) NOT NULL,
  `rol` ENUM('vendedor','administrador') NOT NULL DEFAULT 'vendedor',
  `permisos` JSON NOT NULL,
  `estado` ENUM('activo','inactivo') NOT NULL DEFAULT 'activo',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- Tabla de productos
DROP TABLE IF EXISTS `productos`;
CREATE TABLE `productos` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `codigo` VARCHAR(60) NOT NULL UNIQUE,
  `nombre` VARCHAR(220) NOT NULL,
  `categoria` VARCHAR(120) NOT NULL,
  `precio` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `stock` INT NOT NULL DEFAULT 0,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- Tabla de ventas
DROP TABLE IF EXISTS `ventas`;
CREATE TABLE `ventas` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `fecha` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `vendedor_id` INT UNSIGNED NULL,
  `vendedor_nombre` VARCHAR(120) NOT NULL,
  `total` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `efectivo` DECIMAL(10,2) NULL,
  `cambio` DECIMAL(10,2) NULL,
  `metodo` VARCHAR(60) NOT NULL DEFAULT 'efectivo',
  PRIMARY KEY (`id`),
  INDEX (`vendedor_id`),
  CONSTRAINT `ventas_fk_usuario`
    FOREIGN KEY (`vendedor_id`) REFERENCES `usuarios`(`id`)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- Tabla de items de venta
DROP TABLE IF EXISTS `venta_items`;
CREATE TABLE `venta_items` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `venta_id` INT UNSIGNED NOT NULL,
  `producto_id` INT UNSIGNED NULL,
  `nombre` VARCHAR(220) NOT NULL,
  `cantidad` INT NOT NULL DEFAULT 1,
  `precio` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  INDEX (`venta_id`),
  INDEX (`producto_id`),
  CONSTRAINT `venta_items_fk_venta`
    FOREIGN KEY (`venta_id`) REFERENCES `ventas`(`id`)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `venta_items_fk_producto`
    FOREIGN KEY (`producto_id`) REFERENCES `productos`(`id`)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- Datos iniciales de usuarios
INSERT INTO `usuarios` (`nombre`, `usuario`, `password`, `rol`, `permisos`, `estado`)
VALUES
  ('Admin', 'admin', '1234', 'administrador', JSON_ARRAY('ventas','inventario','reportes','personal'), 'activo'),
  ('Ana López', 'alopez_ventas', 'ana123', 'vendedor', JSON_ARRAY('ventas'), 'activo'),
  ('Pedro Gómez', 'pgomez_box', 'pedro123', 'vendedor', JSON_ARRAY('ventas'), 'activo'),
  ('Carlos Mendoza', 'cmendoza_admin', 'admin123', 'administrador', JSON_ARRAY('ventas','inventario','reportes','personal'), 'activo');

-- Datos iniciales de productos
INSERT INTO `productos` (`codigo`, `nombre`, `categoria`, `precio`, `stock`)
VALUES
  ('7501023', 'Arroz Grano Entero 1Kg', 'Abarrotes Básicos', 1.45, 45),
  ('7501099', 'Detergente Multiusos 900g', 'Limpieza', 3.20, 12),
  ('7502055', 'Aceite Vegetal 1L', 'Abarrotes Básicos', 2.80, 28),
  ('7503011', 'Refresco Cola 2L', 'Bebidas', 1.25, 32),
  ('7504022', 'Pan Molde 680g', 'Panadería', 1.10, 18);

-- Ejemplo de ventas iniciales (opcional)
-- INSERT INTO `ventas` (`vendedor_id`, `vendedor_nombre`, `total`, `efectivo`, `cambio`, `metodo`)
-- VALUES (2, 'Ana López', 12.50, 15.00, 2.50, 'efectivo');
-- INSERT INTO `venta_items` (`venta_id`, `producto_id`, `nombre`, `cantidad`, `precio`)
-- VALUES (1, 1, 'Arroz Grano Entero 1Kg', 2, 1.45);
