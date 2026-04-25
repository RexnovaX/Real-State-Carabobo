-- 1. Creación de Tablas
CREATE TABLE sectores (
    id_sector SERIAL PRIMARY KEY,
    municipio VARCHAR(50), -- 'Valencia', 'San Diego', 'Naguanagua'
    nombre_sector VARCHAR(100)
);

CREATE TABLE inmuebles (
    id_inmueble SERIAL PRIMARY KEY,
    id_sector INTEGER REFERENCES sectores(id_sector),
    tipo_inmueble VARCHAR(50), -- 'Apartamento', 'Casa', 'Townhouse'
    metros_cuadrados NUMERIC,
    habitaciones INTEGER,
    banos INTEGER,
    antiguedad_anios INTEGER,
    precio_referencia NUMERIC,
    estado VARCHAR(20), -- 'Disponible', 'Vendido', 'Alquilado'
    fecha_publicacion DATE
);

CREATE TABLE clientes (
    id_cliente SERIAL PRIMARY KEY,
    nombre_completo VARCHAR(150),
    email VARCHAR(100),
    tipo_perfil VARCHAR(50) -- 'Inversionista', 'Familia', 'Soltero'
);

CREATE TABLE operaciones (
    id_operacion SERIAL PRIMARY KEY,
    id_inmueble INTEGER REFERENCES inmuebles(id_inmueble),
    id_cliente INTEGER REFERENCES clientes(id_cliente),
    tipo_operacion VARCHAR(20), -- 'Venta', 'Alquiler'
    fecha_cierre DATE,
    monto_final NUMERIC
);

-- 2. Inserción de Datos (Sectores)
INSERT INTO sectores (municipio, nombre_sector) VALUES 
('Valencia', 'El Trigal'),
('Valencia', 'Prebo'),
('Valencia', 'La Viña'),
('Naguanagua', 'Mañongo'),
('Naguanagua', 'La Granja'),
('San Diego', 'El Morro'),
('San Diego', 'Valle Verde');

-- 3. Inserción de Datos (Inmuebles)
INSERT INTO inmuebles (id_sector, tipo_inmueble, metros_cuadrados, habitaciones, banos, antiguedad_anios, precio_referencia, estado, fecha_publicacion) VALUES 
(1, 'Casa', 250, 4, 3, 25, 45000, 'Disponible', '2025-10-15'),
(2, 'Apartamento', 85, 3, 2, 15, 22000, 'Vendido', '2025-11-01'),
(3, 'Apartamento', 120, 3, 3, 5, 65000, 'Disponible', '2026-01-20'),
(4, 'Townhouse', 150, 3, 3, 10, 35000, 'Vendido', '2025-09-10'),
(5, 'Apartamento', 70, 2, 1, 20, 15000, 'Alquilado', '2026-02-05'),
(6, 'Townhouse', 180, 4, 3, 8, 42000, 'Disponible', '2026-03-01'),
(7, 'Casa', 300, 5, 4, 30, 55000, 'Vendido', '2025-08-22'),
(2, 'Apartamento', 100, 3, 2, 12, 28000, 'Disponible', '2026-04-01'),
(4, 'Apartamento', 90, 3, 2, 5, 30000, 'Disponible', '2026-03-15'),
(1, 'Townhouse', 200, 3, 3, 15, 38000, 'Vendido', '2025-12-10');

-- 4. Inserción de Datos (Clientes)
INSERT INTO clientes (nombre_completo, email, tipo_perfil) VALUES 
('Carlos Mendoza', 'cmendoza@gmail.com', 'Inversionista'),
('Familia Rojas', 'rojas_fam@hotmail.com', 'Familia'),
('Ana Silva', 'asilva@empresa.com', 'Soltero'),
('Grupo Inmobiliario Z', 'compras@grupo-z.com.ve', 'Inversionista');

-- 5. Inserción de Datos (Operaciones)
INSERT INTO operaciones (id_inmueble, id_cliente, tipo_operacion, fecha_cierre, monto_final) VALUES 
(2, 2, 'Venta', '2025-12-15', 21000), -- Se vendió por menos del precio_referencia
(4, 1, 'Venta', '2025-10-05', 35000),
(7, 4, 'Venta', '2025-11-20', 50000), -- Se vendió por menos del precio_referencia
(5, 3, 'Alquiler', '2026-02-20', 250), -- El alquiler se registra con la mensualidad
(10, 1, 'Venta', '2026-01-15', 38000); -- Carlos Mendoza compró otro Townhouse