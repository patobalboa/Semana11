-- ============================================================================
-- Dataset: dvdventas
-- Descripción: Base de datos de ejemplo para laboratorio de Backup/Restore
-- Fecha: Octubre 2025
-- Versión: 1.0
-- ============================================================================

-- Crear base de datos
CREATE DATABASE bd_lab
    WITH 
    OWNER = postgres
    ENCODING = 'UTF8'
    LC_COLLATE = 'es_ES.UTF-8'
    LC_CTYPE = 'es_ES.UTF-8'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1;

\c bd_lab

-- ============================================================================
-- TABLA: clientes
-- ============================================================================
CREATE TABLE clientes (
    cliente_id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    telefono VARCHAR(20),
    direccion TEXT,
    ciudad VARCHAR(100),
    pais VARCHAR(100),
    fecha_registro DATE DEFAULT CURRENT_DATE,
    activo BOOLEAN DEFAULT TRUE
);

-- ============================================================================
-- TABLA: categorias
-- ============================================================================
CREATE TABLE categorias (
    categoria_id SERIAL PRIMARY KEY,
    nombre_categoria VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT
);

-- ============================================================================
-- TABLA: dvds
-- ============================================================================
CREATE TABLE dvds (
    dvd_id SERIAL PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    categoria_id INTEGER REFERENCES categorias(categoria_id),
    director VARCHAR(150),
    año_lanzamiento INTEGER,
    duracion_minutos INTEGER,
    precio_venta NUMERIC(8,2) NOT NULL,
    precio_alquiler NUMERIC(6,2),
    stock_disponible INTEGER DEFAULT 0,
    clasificacion VARCHAR(10) -- G, PG, PG-13, R, NC-17
);

-- ============================================================================
-- TABLA: ventas
-- ============================================================================
CREATE TABLE ventas (
    venta_id SERIAL PRIMARY KEY,
    cliente_id INTEGER REFERENCES clientes(cliente_id),
    dvd_id INTEGER REFERENCES dvds(dvd_id),
    fecha_venta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cantidad INTEGER DEFAULT 1,
    precio_unitario NUMERIC(8,2),
    total NUMERIC(10,2),
    tipo_transaccion VARCHAR(20) -- 'venta' o 'alquiler'
);

-- ============================================================================
-- TABLA: empleados
-- ============================================================================
CREATE TABLE empleados (
    empleado_id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    puesto VARCHAR(100),
    email VARCHAR(150) UNIQUE,
    salario NUMERIC(10,2),
    fecha_contratacion DATE DEFAULT CURRENT_DATE,
    activo BOOLEAN DEFAULT TRUE
);

-- ============================================================================
-- INSERTAR DATOS: categorias
-- ============================================================================
INSERT INTO categorias (nombre_categoria, descripcion) VALUES
('Acción', 'Películas de acción y aventura'),
('Comedia', 'Películas de humor y comedia'),
('Drama', 'Películas dramáticas y emotivas'),
('Ciencia Ficción', 'Películas de ciencia ficción y futuristas'),
('Terror', 'Películas de terror y suspenso'),
('Romance', 'Películas románticas'),
('Infantil', 'Películas para niños y familia'),
('Documental', 'Documentales educativos'),
('Musical', 'Películas musicales'),
('Thriller', 'Películas de suspenso psicológico');

-- ============================================================================
-- INSERTAR DATOS: clientes
-- ============================================================================
INSERT INTO clientes (nombre, apellido, email, telefono, direccion, ciudad, pais) VALUES
('Juan', 'Pérez', 'juan.perez@email.com', '+56912345001', 'Av. Principal 123', 'Santiago', 'Chile'),
('María', 'González', 'maria.gonzalez@email.com', '+56912345002', 'Calle Los Aromos 456', 'Valparaíso', 'Chile'),
('Carlos', 'Rodríguez', 'carlos.rodriguez@email.com', '+56912345003', 'Pasaje Los Pinos 789', 'Concepción', 'Chile'),
('Ana', 'Martínez', 'ana.martinez@email.com', '+56912345004', 'Av. Libertador 321', 'La Serena', 'Chile'),
('Pedro', 'López', 'pedro.lopez@email.com', '+56912345005', 'Calle Nueva 654', 'Temuco', 'Chile'),
('Laura', 'Fernández', 'laura.fernandez@email.com', '+56912345006', 'Av. Brasil 987', 'Valparaíso', 'Chile'),
('Diego', 'Sánchez', 'diego.sanchez@email.com', '+56912345007', 'Pasaje Cordillera 147', 'Santiago', 'Chile'),
('Sofía', 'Ramírez', 'sofia.ramirez@email.com', '+56912345008', 'Calle Larga 258', 'Viña del Mar', 'Chile'),
('Miguel', 'Torres', 'miguel.torres@email.com', '+56912345009', 'Av. Los Héroes 369', 'Rancagua', 'Chile'),
('Valentina', 'Flores', 'valentina.flores@email.com', '+56912345010', 'Pasaje Esperanza 741', 'Antofagasta', 'Chile'),
('Javier', 'Morales', 'javier.morales@email.com', '+56912345011', 'Calle Oriente 852', 'Iquique', 'Chile'),
('Camila', 'Vargas', 'camila.vargas@email.com', '+56912345012', 'Av. Costanera 963', 'Puerto Montt', 'Chile'),
('Andrés', 'Castro', 'andres.castro@email.com', '+56912345013', 'Pasaje Norte 159', 'Talca', 'Chile'),
('Isabella', 'Muñoz', 'isabella.munoz@email.com', '+56912345014', 'Calle Sur 753', 'Arica', 'Chile'),
('Sebastián', 'Rojas', 'sebastian.rojas@email.com', '+56912345015', 'Av. Pacifico 357', 'Copiapó', 'Chile'),
('Francisca', 'Silva', 'francisca.silva@email.com', '+56912345016', 'Pasaje Los Olivos 486', 'Chillán', 'Chile'),
('Matías', 'Campos', 'matias.campos@email.com', '+56912345017', 'Calle Progreso 159', 'Osorno', 'Chile'),
('Catalina', 'Herrera', 'catalina.herrera@email.com', '+56912345018', 'Av. Independencia 753', 'Valdivia', 'Chile'),
('Tomás', 'Núñez', 'tomas.nunez@email.com', '+56912345019', 'Pasaje Libertad 951', 'Punta Arenas', 'Chile'),
('Martina', 'Parra', 'martina.parra@email.com', '+56912345020', 'Calle Victoria 357', 'Santiago', 'Chile');

-- ============================================================================
-- INSERTAR DATOS: dvds
-- ============================================================================
INSERT INTO dvds (titulo, categoria_id, director, año_lanzamiento, duracion_minutos, precio_venta, precio_alquiler, stock_disponible, clasificacion) VALUES
('El Padrino', 3, 'Francis Ford Coppola', 1972, 175, 12990, 2990, 8, 'R'),
('Inception', 4, 'Christopher Nolan', 2010, 148, 14990, 3490, 12, 'PG-13'),
('Toy Story', 7, 'John Lasseter', 1995, 81, 9990, 2490, 15, 'G'),
('El Resplandor', 5, 'Stanley Kubrick', 1980, 146, 11990, 2990, 6, 'R'),
('Titanic', 6, 'James Cameron', 1997, 195, 13990, 3290, 10, 'PG-13'),
('Matrix', 4, 'Lana Wachowski', 1999, 136, 12990, 2990, 14, 'R'),
('La La Land', 9, 'Damien Chazelle', 2016, 128, 15990, 3990, 7, 'PG-13'),
('Interestelar', 4, 'Christopher Nolan', 2014, 169, 16990, 4490, 9, 'PG-13'),
('El Silencio de los Inocentes', 10, 'Jonathan Demme', 1991, 118, 10990, 2790, 5, 'R'),
('Volver al Futuro', 1, 'Robert Zemeckis', 1985, 116, 11990, 2990, 11, 'PG'),
('Pulp Fiction', 3, 'Quentin Tarantino', 1994, 154, 12990, 3290, 8, 'R'),
('Gladiador', 1, 'Ridley Scott', 2000, 155, 13990, 3490, 10, 'R'),
('Forrest Gump', 3, 'Robert Zemeckis', 1994, 142, 12990, 3290, 13, 'PG-13'),
('El Señor de los Anillos: La Comunidad', 1, 'Peter Jackson', 2001, 178, 15990, 3990, 16, 'PG-13'),
('El Club de la Pelea', 3, 'David Fincher', 1999, 139, 11990, 2990, 7, 'R'),
('Buscando a Nemo', 7, 'Andrew Stanton', 2003, 100, 10990, 2790, 18, 'G'),
('Avatar', 4, 'James Cameron', 2009, 162, 17990, 4990, 14, 'PG-13'),
('La Lista de Schindler', 3, 'Steven Spielberg', 1993, 195, 13990, 3490, 5, 'R'),
('Coco', 7, 'Lee Unkrich', 2017, 105, 14990, 3490, 20, 'PG'),
('El Caballero de la Noche', 1, 'Christopher Nolan', 2008, 152, 14990, 3790, 11, 'PG-13'),
('Parásitos', 10, 'Bong Joon-ho', 2019, 132, 16990, 4290, 8, 'R'),
('El Gran Hotel Budapest', 2, 'Wes Anderson', 2014, 99, 13990, 3290, 6, 'R'),
('Planeta Tierra II', 8, 'Varios', 2016, 300, 19990, 5990, 4, 'G'),
('Cantando bajo la Lluvia', 9, 'Stanley Donen', 1952, 103, 8990, 2290, 3, 'G'),
('Se7en', 10, 'David Fincher', 1995, 127, 11990, 2990, 7, 'R');

-- ============================================================================
-- INSERTAR DATOS: empleados
-- ============================================================================
INSERT INTO empleados (nombre, apellido, puesto, email, salario, fecha_contratacion) VALUES
('Roberto', 'Navarro', 'Gerente General', 'roberto.navarro@dvdventas.cl', 2500000, '2020-01-15'),
('Patricia', 'Díaz', 'Jefe de Ventas', 'patricia.diaz@dvdventas.cl', 1800000, '2020-03-01'),
('Eduardo', 'Vega', 'Vendedor Senior', 'eduardo.vega@dvdventas.cl', 1200000, '2021-06-10'),
('Gloria', 'Méndez', 'Vendedora', 'gloria.mendez@dvdventas.cl', 900000, '2022-02-14'),
('Fernando', 'Bravo', 'Encargado de Bodega', 'fernando.bravo@dvdventas.cl', 1000000, '2020-08-20'),
('Claudia', 'Araya', 'Cajera', 'claudia.araya@dvdventas.cl', 850000, '2022-11-05'),
('Ricardo', 'Salinas', 'Soporte TI', 'ricardo.salinas@dvdventas.cl', 1500000, '2021-04-12'),
('Mónica', 'Peña', 'Contadora', 'monica.pena@dvdventas.cl', 1600000, '2020-05-18');

-- ============================================================================
-- INSERTAR DATOS: ventas
-- ============================================================================
INSERT INTO ventas (cliente_id, dvd_id, fecha_venta, cantidad, precio_unitario, total, tipo_transaccion) VALUES
(1, 3, '2025-10-01 10:30:00', 1, 9990, 9990, 'venta'),
(2, 6, '2025-10-01 11:45:00', 1, 12990, 12990, 'venta'),
(3, 16, '2025-10-02 14:20:00', 2, 10990, 21980, 'venta'),
(4, 19, '2025-10-02 15:30:00', 1, 14990, 14990, 'venta'),
(5, 2, '2025-10-03 09:15:00', 1, 3490, 3490, 'alquiler'),
(6, 8, '2025-10-03 10:45:00', 1, 4490, 4490, 'alquiler'),
(7, 14, '2025-10-04 16:00:00', 1, 15990, 15990, 'venta'),
(8, 20, '2025-10-04 17:30:00', 1, 14990, 14990, 'venta'),
(9, 1, '2025-10-05 11:00:00', 1, 2990, 2990, 'alquiler'),
(10, 17, '2025-10-05 12:30:00', 1, 17990, 17990, 'venta'),
(11, 7, '2025-10-06 13:45:00', 1, 3990, 3990, 'alquiler'),
(12, 11, '2025-10-06 14:20:00', 1, 12990, 12990, 'venta'),
(13, 10, '2025-10-07 10:15:00', 1, 11990, 11990, 'venta'),
(14, 18, '2025-10-07 11:30:00', 1, 13990, 13990, 'venta'),
(15, 5, '2025-10-08 15:00:00', 1, 3290, 3290, 'alquiler'),
(16, 13, '2025-10-08 16:45:00', 1, 12990, 12990, 'venta'),
(17, 21, '2025-10-09 09:30:00', 1, 16990, 16990, 'venta'),
(18, 4, '2025-10-09 10:50:00', 1, 2990, 2990, 'alquiler'),
(19, 22, '2025-10-10 14:15:00', 1, 13990, 13990, 'venta'),
(20, 12, '2025-10-10 15:30:00', 1, 13990, 13990, 'venta'),
(1, 9, '2025-10-11 11:20:00', 1, 2790, 2790, 'alquiler'),
(3, 15, '2025-10-11 12:40:00', 1, 11990, 11990, 'venta'),
(5, 23, '2025-10-12 13:50:00', 1, 19990, 19990, 'venta'),
(7, 24, '2025-10-12 14:25:00', 1, 8990, 8990, 'venta'),
(9, 25, '2025-10-13 10:05:00', 1, 11990, 11990, 'venta'),
(11, 3, '2025-10-13 11:15:00', 1, 2490, 2490, 'alquiler'),
(13, 19, '2025-10-14 15:45:00', 2, 14990, 29980, 'venta'),
(15, 16, '2025-10-14 16:30:00', 1, 2790, 2790, 'alquiler'),
(17, 8, '2025-10-15 09:50:00', 1, 16990, 16990, 'venta'),
(19, 20, '2025-10-15 10:20:00', 1, 3790, 3790, 'alquiler'),
(2, 14, '2025-10-16 13:10:00', 1, 15990, 15990, 'venta'),
(4, 6, '2025-10-16 14:35:00', 1, 2990, 2990, 'alquiler'),
(6, 17, '2025-10-17 11:40:00', 1, 17990, 17990, 'venta'),
(8, 2, '2025-10-17 12:55:00', 1, 3490, 3490, 'alquiler'),
(10, 21, '2025-10-18 15:20:00', 1, 16990, 16990, 'venta'),
(12, 7, '2025-10-18 16:10:00', 1, 3990, 3990, 'alquiler'),
(14, 13, '2025-10-19 10:30:00', 1, 12990, 12990, 'venta'),
(16, 10, '2025-10-19 11:45:00', 1, 11990, 11990, 'venta'),
(18, 1, '2025-10-20 14:00:00', 1, 2990, 2990, 'alquiler'),
(20, 5, '2025-10-20 15:25:00', 1, 13990, 13990, 'venta');

-- ============================================================================
-- CREAR ÍNDICES
-- ============================================================================
CREATE INDEX idx_clientes_email ON clientes(email);
CREATE INDEX idx_clientes_ciudad ON clientes(ciudad);
CREATE INDEX idx_dvds_categoria ON dvds(categoria_id);
CREATE INDEX idx_dvds_titulo ON dvds(titulo);
CREATE INDEX idx_ventas_fecha ON ventas(fecha_venta);
CREATE INDEX idx_ventas_cliente ON ventas(cliente_id);
CREATE INDEX idx_ventas_dvd ON ventas(dvd_id);

-- ============================================================================
-- CREAR VISTAS
-- ============================================================================
CREATE OR REPLACE VIEW v_ventas_detalle AS
SELECT 
    v.venta_id,
    c.nombre || ' ' || c.apellido AS cliente,
    c.email,
    d.titulo AS pelicula,
    cat.nombre_categoria AS categoria,
    v.fecha_venta,
    v.cantidad,
    v.precio_unitario,
    v.total,
    v.tipo_transaccion
FROM ventas v
JOIN clientes c ON v.cliente_id = c.cliente_id
JOIN dvds d ON v.dvd_id = d.dvd_id
JOIN categorias cat ON d.categoria_id = cat.categoria_id
ORDER BY v.fecha_venta DESC;

CREATE OR REPLACE VIEW v_top_clientes AS
SELECT 
    c.cliente_id,
    c.nombre || ' ' || c.apellido AS cliente,
    c.ciudad,
    COUNT(v.venta_id) AS total_compras,
    SUM(v.total) AS total_gastado
FROM clientes c
JOIN ventas v ON c.cliente_id = v.cliente_id
GROUP BY c.cliente_id, c.nombre, c.apellido, c.ciudad
ORDER BY total_gastado DESC
LIMIT 10;

CREATE OR REPLACE VIEW v_inventario_disponible AS
SELECT 
    d.dvd_id,
    d.titulo,
    cat.nombre_categoria,
    d.director,
    d.año_lanzamiento,
    d.precio_venta,
    d.precio_alquiler,
    d.stock_disponible,
    d.clasificacion
FROM dvds d
JOIN categorias cat ON d.categoria_id = cat.categoria_id
WHERE d.stock_disponible > 0
ORDER BY cat.nombre_categoria, d.titulo;

-- ============================================================================
-- ESTADÍSTICAS
-- ============================================================================
-- Actualizar estadísticas para mejor rendimiento
ANALYZE clientes;
ANALYZE categorias;
ANALYZE dvds;
ANALYZE ventas;
ANALYZE empleados;

-- ============================================================================
-- COMENTARIOS
-- ============================================================================
COMMENT ON TABLE clientes IS 'Tabla de clientes de la tienda DVD Ventas';
COMMENT ON TABLE categorias IS 'Categorías de películas disponibles';
COMMENT ON TABLE dvds IS 'Inventario de DVDs disponibles para venta y alquiler';
COMMENT ON TABLE ventas IS 'Registro de todas las transacciones (ventas y alquileres)';
COMMENT ON TABLE empleados IS 'Personal de la tienda DVD Ventas';

-- ============================================================================
-- VERIFICACIÓN FINAL
-- ============================================================================
SELECT 'Base de datos creada exitosamente!' AS mensaje;

SELECT 
    'clientes' AS tabla, 
    COUNT(*) AS registros 
FROM clientes
UNION ALL
SELECT 'categorias', COUNT(*) FROM categorias
UNION ALL
SELECT 'dvds', COUNT(*) FROM dvds
UNION ALL
SELECT 'ventas', COUNT(*) FROM ventas
UNION ALL
SELECT 'empleados', COUNT(*) FROM empleados;

-- ============================================================================
-- FIN DEL SCRIPT
-- ============================================================================
