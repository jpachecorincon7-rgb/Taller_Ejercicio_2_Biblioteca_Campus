-- PARTE 1. DDL (Data Definition Language)


-- 1.1 Crea la base de datos biblioteca_campus y selecciónala.
--     Se incluye DROP DATABASE IF EXISTS para permitir re-ejecutar el script
--     de principio a fin sin errores.
DROP DATABASE IF EXISTS biblioteca_campus;
CREATE DATABASE biblioteca_campus
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE biblioteca_campus;

-- 1.2 Crea las tablas autor (id, nombre, nacionalidad) y libro (id, titulo,
--     genero, anio, id_autor) con su FOREIGN KEY hacia autor.
CREATE TABLE autor (
    id INT NOT NULL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    nacionalidad VARCHAR(60) NOT NULL
);

CREATE TABLE libro (
    id INT NOT NULL PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    genero VARCHAR(50) NOT NULL,
    anio INT NOT NULL,
    id_autor INT NOT NULL,
    CONSTRAINT fk_libro_autor
        FOREIGN KEY (id_autor) REFERENCES autor(id)
);

-- 1.3 Crea la tabla socio (id, nombre, programa, telefono VARCHAR(10)) sin
--     llave primaria y luego agrégala con ALTER TABLE ... ADD PRIMARY KEY.
CREATE TABLE socio (
    id INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    programa VARCHAR(100) NOT NULL,
    telefono VARCHAR(10) NULL
);

ALTER TABLE socio
    ADD PRIMARY KEY (id);

-- 1.4 Con ALTER TABLE ... MODIFY amplía el teléfono a VARCHAR(15) para
--     admitir el indicativo +57.
ALTER TABLE socio
    MODIFY COLUMN telefono VARCHAR(15) NULL;

-- 1.5 Con ALTER TABLE ... ADD COLUMN agrega a libro la columna ejemplares
--     (INT, por defecto 1).
ALTER TABLE libro
    ADD COLUMN ejemplares INT NOT NULL DEFAULT 1;

-- 1.6 Crea la tabla prestamo (id autoincremental, id_libro, id_socio,
--     fecha_prestamo, fecha_devolucion que admite NULL) con dos FOREIGN KEY.
CREATE TABLE prestamo (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_libro INT NOT NULL,
    id_socio INT NOT NULL,
    fecha_prestamo DATE NOT NULL,
    fecha_devolucion DATE NULL DEFAULT NULL,
    CONSTRAINT fk_prestamo_libro
        FOREIGN KEY (id_libro) REFERENCES libro(id),
    CONSTRAINT fk_prestamo_socio
        FOREIGN KEY (id_socio) REFERENCES socio(id)
);

-- Verificación de estructura DDL
SHOW TABLES;
DESCRIBE autor;
DESCRIBE libro;
DESCRIBE socio;
DESCRIBE prestamo;



-- PARTE 2. DML (Data Manipulation Language)


-- 2.1 Inserta 5 autores, 9 libros, 6 socios y 12 préstamos.
--     Orden obligatorio por integridad referencial:
--     autor -> libro -> socio -> prestamo.

-- 5 autores
INSERT INTO autor (id, nombre, nacionalidad) VALUES
    (1, 'Gabriel García Márquez', 'Colombiana'),
    (2, 'Julio Cortázar', 'Argentina'),
    (3, 'Carlos Fuentes', 'Mexicana'),
    (4, 'Isabel Allende', 'Chilena'),
    (5, 'Robert C. Martin', 'Estadounidense');

-- 9 libros (IDs 101 a 109)
INSERT INTO libro (id, titulo, genero, anio, id_autor, ejemplares) VALUES
    (101, 'La muerte de Artemio Cruz', 'Novela', 1962, 3, 2),
    (102, 'Rayuela', 'Novela', 1963, 2, 2),
    (103, 'Cien años de soledad', 'Novela', 1967, 1, 3),
    (104, 'La casa de los espíritus', 'Novela', 1982, 4, 2),
    (105, 'El amor en los tiempos del cólera', 'Novela', 1985, 1, 4),
    (106, 'Eva Luna', 'Novela', 1987, 4, 1),
    (107, 'Inés del alma mía', 'Novela', 2006, 4, 2),
    (108, 'Clean Code', 'Tecnología', 2008, 5, 4),
    (109, 'Clean Architecture', 'Tecnología', 2017, 5, 2);

-- 6 socios (ID 4: Jorge sin teléfono inicial; ID 6: Andrés)
INSERT INTO socio (id, nombre, programa, telefono) VALUES
    (1, 'Carlos Pérez', 'Ingeniería de Sistemas', '3001112233'),
    (2, 'Laura Gómez', 'Administración de Empresas', '3012223344'),
    (3, 'Sofía Martínez', 'Derecho', '3103334455'),
    (4, 'Jorge Ramírez', 'Ingeniería Civil', NULL),
    (5, 'Valentina Torres', 'Psicología', '3155556677'),
    (6, 'Andrés López', 'Economía', '3206667788');

-- 12 préstamos (IDs autoincrementales 1 a 12)
-- Préstamo 5: Carlos (socio 1) con "Rayuela" (libro 102), pendiente antes del 2.2
-- Préstamos 3, 8, 9 y 11: pendientes (fecha_devolucion = NULL)
-- Préstamos 6 y 12: pertenecen a Andrés (socio 6), eliminados en 2.5
INSERT INTO prestamo (id_libro, id_socio, fecha_prestamo, fecha_devolucion) VALUES
    (101, 1, '2026-10-01', '2026-10-10'),
    (103, 2, '2026-10-03', '2026-10-15'),
    (104, 3, '2026-10-05', NULL),
    (108, 4, '2026-10-08', '2026-10-20'),
    (102, 1, '2026-11-01', NULL),
    (105, 6, '2026-10-12', '2026-10-22'),
    (106, 5, '2026-10-18', '2026-10-28'),
    (108, 2, '2026-11-03', NULL),
    (109, 4, '2026-11-05', NULL),
    (107, 3, '2026-10-20', '2026-11-02'),
    (103, 5, '2026-11-10', NULL),
    (109, 6, '2026-10-25', '2026-11-04');

-- 2.2 Carlos devolvió "Rayuela" el 2026-11-16: actualiza el préstamo 5.
UPDATE prestamo
SET fecha_devolucion = '2026-11-16'
WHERE id = 5;

-- 2.3 Jorge registró su teléfono +573186665544: actualízalo.
UPDATE socio
SET telefono = '+573186665544'
WHERE id = 4;

-- 2.4 Se compró un ejemplar más de cada libro de Tecnología: actualiza todos
--     con una sola sentencia. (Afecta 2 filas: 108 -> 5, 109 -> 3)
--     Se desactiva temporalmente SQL_SAFE_UPDATES para permitir el UPDATE por
--     una columna que no es llave (genero) en MySQL Workbench (evita error 1175).
SET SQL_SAFE_UPDATES = 0;
UPDATE libro
SET ejemplares = ejemplares + 1
WHERE genero = 'Tecnología';
SET SQL_SAFE_UPDATES = 1;

-- 2.5 Andrés (socio 6) se retira: elimina primero sus préstamos y luego el socio.
--     Explicación: El orden importa por la integridad referencial que impone la
--     llave foránea fk_prestamo_socio (prestamo.id_socio -> socio.id). Si se
--     intenta borrar primero al socio 6, MySQL rechaza la operación con el
--     error 1451 porque existen registros hijos en prestamo que lo referencian.
--     Al eliminar primero sus préstamos y luego el socio, se conserva la
--     consistencia referencial de la base de datos.
DELETE FROM prestamo
WHERE id_socio = 6;

DELETE FROM socio
WHERE id = 6;

-- Verificación de datos luego de las operaciones DML
SELECT * FROM autor;
SELECT * FROM libro;
SELECT * FROM socio;
SELECT * FROM prestamo;



-- PARTE 3. DQL (Data Query Language)

-- Q1. Libros publicados antes de 1980, del más antiguo al más reciente.
--     Resultado esperado: 3 filas (1962, 1963, 1967).
SELECT *
FROM libro
WHERE anio < 1980
ORDER BY anio ASC;

-- Q2. Novelas publicadas en 1980 o después.
--     Resultado esperado: 4 filas.
SELECT *
FROM libro
WHERE genero = 'Novela'
  AND anio >= 1980;

-- Q3. Libros que no son novelas o que tienen 3 ejemplares o más.
--     Resultado esperado: 4 filas.
SELECT *
FROM libro
WHERE NOT genero = 'Novela'
   OR ejemplares >= 3;

-- Q4. Préstamos pendientes por devolver.
--     Resultado esperado: 4 filas (préstamos 3, 8, 9 y 11).
SELECT *
FROM prestamo
WHERE fecha_devolucion IS NULL;