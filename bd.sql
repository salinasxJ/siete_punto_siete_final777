-- =====================================================
-- BASE DE DATOS: siete_punto_siete (E-COMMERCE REAL)
-- =====================================================

DROP DATABASE IF EXISTS siete_punto_siete;
CREATE DATABASE siete_punto_siete
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE siete_punto_siete;

-- =====================================================
-- TABLA: roles
-- =====================================================
CREATE TABLE roles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    estado TINYINT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO roles (nombre) VALUES
('Administrador'),
('Vendedor'),
('Cliente');

-- =====================================================
-- TABLA: usuarios (admins y empleados)
-- =====================================================
CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(120) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    rol_id INT NOT NULL,
    estado TINYINT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NULL,
    deleted_at TIMESTAMP NULL,

    FOREIGN KEY (rol_id) REFERENCES roles(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

INSERT INTO usuarios (nombre, correo, password, rol_id)
VALUES ('Admin 7punto7', 'admin@7punto7.com', 'HASH_GENERADO_BACKEND', 1);

-- =====================================================
-- TABLA: clientes
-- =====================================================
CREATE TABLE clientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    documento VARCHAR(50),
    telefono VARCHAR(20),
    correo VARCHAR(120) UNIQUE,
    estado TINYINT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

-- =====================================================
-- TABLA: direcciones_clientes
-- =====================================================
CREATE TABLE direcciones_clientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    direccion TEXT NOT NULL,
    ciudad VARCHAR(100),
    departamento VARCHAR(100),
    principal TINYINT DEFAULT 0,

    FOREIGN KEY (cliente_id) REFERENCES clientes(id)
);

-- =====================================================
-- TABLA: categorias
-- =====================================================
CREATE TABLE categorias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    estado TINYINT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO categorias (nombre, descripcion) VALUES
('Busos', 'Busos urbanos y casuales'),
('Sacos', 'Sacos premium y básicos'),
('Ediciones Limitadas', 'Colecciones especiales');

-- =====================================================
-- TABLA: productos
-- =====================================================
CREATE TABLE productos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    precio DECIMAL(10,2) NOT NULL CHECK (precio >= 0),
    categoria_id INT NOT NULL,
    estado TINYINT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NULL,
    deleted_at TIMESTAMP NULL,

    FOREIGN KEY (categoria_id) REFERENCES categorias(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

-- =====================================================
-- TABLA: tallas
-- =====================================================
CREATE TABLE tallas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(10) NOT NULL UNIQUE
);

INSERT INTO tallas (nombre) VALUES ('XS'), ('S'), ('M'), ('L'), ('XL');

-- =====================================================
-- TABLA: colores
-- =====================================================
CREATE TABLE colores (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    codigo_hex VARCHAR(7)
);

INSERT INTO colores (nombre, codigo_hex) VALUES
('Negro', '#000000'),
('Blanco', '#FFFFFF'),
('Gris', '#808080');

-- =====================================================
-- TABLA: inventario (stock por talla y color)
-- =====================================================
CREATE TABLE inventario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    producto_id INT NOT NULL,
    talla_id INT NOT NULL,
    color_id INT NOT NULL,
    stock INT NOT NULL CHECK (stock >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (producto_id) REFERENCES productos(id),
    FOREIGN KEY (talla_id) REFERENCES tallas(id),
    FOREIGN KEY (color_id) REFERENCES colores(id),

    UNIQUE (producto_id, talla_id, color_id)
);

-- =====================================================
-- TABLA: movimientos_inventario (auditoría)
-- =====================================================
CREATE TABLE movimientos_inventario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    inventario_id INT NOT NULL,
    tipo ENUM('ENTRADA','SALIDA','AJUSTE') NOT NULL,
    cantidad INT NOT NULL,
    motivo VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (inventario_id) REFERENCES inventario(id)
);

-- =====================================================
-- TABLA: imagenes_productos
-- =====================================================
CREATE TABLE imagenes_productos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    producto_id INT NOT NULL,
    url VARCHAR(255) NOT NULL,
    principal TINYINT DEFAULT 0,

    FOREIGN KEY (producto_id) REFERENCES productos(id)
    ON DELETE CASCADE
);

-- =====================================================
-- TABLA: promociones
-- =====================================================
CREATE TABLE promociones (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100),
    tipo ENUM('PORCENTAJE','FIJO') NOT NULL,
    valor DECIMAL(10,2) NOT NULL CHECK (valor >= 0),
    fecha_inicio DATE,
    fecha_fin DATE,
    estado TINYINT DEFAULT 1
);

CREATE TABLE productos_promociones (
    producto_id INT NOT NULL,
    promocion_id INT NOT NULL,
    PRIMARY KEY (producto_id, promocion_id),
    FOREIGN KEY (producto_id) REFERENCES productos(id),
    FOREIGN KEY (promocion_id) REFERENCES promociones(id)
);

-- =====================================================
-- TABLA: cupones
-- =====================================================
CREATE TABLE cupones (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(50) NOT NULL UNIQUE,
    tipo ENUM('PORCENTAJE','FIJO') NOT NULL,
    valor DECIMAL(10,2) NOT NULL CHECK (valor >= 0),
    fecha_inicio DATE,
    fecha_fin DATE,
    usos_maximos INT,
    usos_actuales INT DEFAULT 0,
    estado TINYINT DEFAULT 1
);

-- =====================================================
-- TABLA: carritos
-- =====================================================
CREATE TABLE carritos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    estado ENUM('ABIERTO','CONVERTIDO') DEFAULT 'ABIERTO',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (cliente_id) REFERENCES clientes(id)
);

CREATE TABLE carrito_detalle (
    id INT AUTO_INCREMENT PRIMARY KEY,
    carrito_id INT NOT NULL,
    producto_id INT NOT NULL,
    talla_id INT NOT NULL,
    color_id INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),

    FOREIGN KEY (carrito_id) REFERENCES carritos(id)
    ON DELETE CASCADE,
    FOREIGN KEY (producto_id) REFERENCES productos(id)
);

-- =====================================================
-- TABLA: pedidos
-- =====================================================
CREATE TABLE pedidos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    total DECIMAL(10,2) DEFAULT 0,
    estado ENUM('PENDIENTE','PAGADO','ENVIADO','ENTREGADO','CANCELADO') DEFAULT 'PENDIENTE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (cliente_id) REFERENCES clientes(id)
);

CREATE TABLE pedidos_cupones (
    pedido_id INT NOT NULL,
    cupon_id INT NOT NULL,
    PRIMARY KEY (pedido_id, cupon_id),
    FOREIGN KEY (pedido_id) REFERENCES pedidos(id),
    FOREIGN KEY (cupon_id) REFERENCES cupones(id)
);

-- =====================================================
-- TABLA: detalle_pedidos
-- =====================================================
CREATE TABLE detalle_pedidos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT NOT NULL,
    producto_id INT NOT NULL,
    talla_id INT NOT NULL,
    color_id INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (pedido_id) REFERENCES pedidos(id)
    ON DELETE CASCADE,
    FOREIGN KEY (producto_id) REFERENCES productos(id)
);

-- =====================================================
-- TABLA: pagos
-- =====================================================
CREATE TABLE pagos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT NOT NULL,
    metodo ENUM('NEQUI','DAVIPLATA','PSE','TARJETA','EFECTIVO') NOT NULL,
    referencia VARCHAR(100),
    estado ENUM('APROBADO','RECHAZADO','PENDIENTE') DEFAULT 'PENDIENTE',
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (pedido_id) REFERENCES pedidos(id)
);

-- =====================================================
-- TABLA: envios y logística
-- =====================================================
CREATE TABLE envios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT NOT NULL,
    direccion TEXT NOT NULL,
    ciudad VARCHAR(100),
    estado ENUM('PREPARANDO','ENVIADO','ENTREGADO') DEFAULT 'PREPARANDO',
    fecha_envio TIMESTAMP NULL,

    FOREIGN KEY (pedido_id) REFERENCES pedidos(id)
);

CREATE TABLE transportadoras (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20),
    estado TINYINT DEFAULT 1
);

CREATE TABLE envios_transportadora (
    envio_id INT NOT NULL,
    transportadora_id INT NOT NULL,
    guia VARCHAR(100),

    PRIMARY KEY (envio_id, transportadora_id),
    FOREIGN KEY (envio_id) REFERENCES envios(id),
    FOREIGN KEY (transportadora_id) REFERENCES transportadoras(id)
);

-- =====================================================
-- TABLA: logs de acceso (auditoría)
-- =====================================================
CREATE TABLE logs_acceso (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT,
    ip VARCHAR(45),
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    accion VARCHAR(100),

    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
);

-- =====================================================
-- TRIGGERS
-- =====================================================
DELIMITER $$

CREATE TRIGGER trg_descontar_stock
AFTER INSERT ON detalle_pedidos
FOR EACH ROW
BEGIN
    UPDATE inventario
    SET stock = stock - NEW.cantidad
    WHERE producto_id = NEW.producto_id
      AND talla_id = NEW.talla_id
      AND color_id = NEW.color_id;

    INSERT INTO movimientos_inventario (inventario_id, tipo, cantidad, motivo)
    SELECT id, 'SALIDA', NEW.cantidad, 'Venta'
    FROM inventario
    WHERE producto_id = NEW.producto_id
      AND talla_id = NEW.talla_id
      AND color_id = NEW.color_id;
END$$

CREATE TRIGGER trg_actualizar_total
AFTER INSERT ON detalle_pedidos
FOR EACH ROW
BEGIN
    UPDATE pedidos
    SET total = (
        SELECT SUM(subtotal)
        FROM detalle_pedidos
        WHERE pedido_id = NEW.pedido_id
    )
    WHERE id = NEW.pedido_id;
END$$

DELIMITER ;

-- =====================================================
-- VISTAS PARA REPORTES
-- =====================================================
CREATE VIEW vista_stock AS
SELECT 
    p.nombre AS producto,
    t.nombre AS talla,
    c.nombre AS color,
    i.stock
FROM inventario i
JOIN productos p ON i.producto_id = p.id
JOIN tallas t ON i.talla_id = t.id
JOIN colores c ON i.color_id = c.id;

CREATE VIEW vista_ventas_diarias AS
SELECT 
    DATE(created_at) AS fecha,
    COUNT(*) AS pedidos,
    SUM(total) AS total_ventas
FROM pedidos
WHERE estado <> 'CANCELADO'
GROUP BY DATE(created_at);