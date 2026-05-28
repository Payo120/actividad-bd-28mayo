/* Crear una base de datos llamada "universidadDB", la cual maneja 2 modulos: el academico y seguridad
Modulo academico: carrera y estudiante
Modulo seguridad: cargo, usuario
*/

USE master;
GO 

-- Validación para eliminar la base de datos si ya existe, útil para pruebas repetitivas
IF EXISTS(SELECT * FROM sys.databases WHERE name = 'universidadDB')
BEGIN
    DROP DATABASE universidadDB;
END
GO

CREATE DATABASE universidadDB;
GO

USE universidadDB;
GO

-- Schema es un contenedor logico que sirve para organizar objetos dentro de una DB
CREATE SCHEMA Academico;
GO

CREATE SCHEMA Seguridad;
GO

-- ==========================================
-- MÓDULO ACADÉMICO
-- ==========================================

CREATE TABLE Academico.Carrera(
    id INT IDENTITY(1,1),
    nombre NVARCHAR(100) NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    -- Buenas prácticas: Nombres explícitos para restricciones DEFAULT
    created_at DATETIME CONSTRAINT DF_Carrera_CreatedAt DEFAULT GETDATE(),
    update_at DATETIME NULL,
    delete_at DATETIME NULL,
    
    -- PK con nombre personalizado
    CONSTRAINT PK_Carrera PRIMARY KEY (id),
    -- UNIQUE para no repetir nombres de carreras
    CONSTRAINT UQ_Carrera_Nombre UNIQUE (nombre),
    -- CHECK: Precios mayores que cero
    CONSTRAINT CK_Carrera_Precio CHECK (precio > 0) 
);
GO

CREATE TABLE Academico.Estudiante(
    id INT IDENTITY(1,1),
    cif NVARCHAR(8) NOT NULL,
    nombres NVARCHAR(60) NOT NULL,
    apellidos NVARCHAR(60) NOT NULL,
    fechaNac DATETIME NOT NULL,
    email NVARCHAR(120) NOT NULL,
    idCarrera INT NOT NULL,
    
    CONSTRAINT PK_Estudiante PRIMARY KEY (id),
    CONSTRAINT UQ_Estudiante_Cif UNIQUE (cif),
    CONSTRAINT UQ_Estudiante_Email UNIQUE (email),
    -- FK con nombre personalizado
    CONSTRAINT FK_Estudiante_Carrera FOREIGN KEY (idCarrera) REFERENCES Academico.Carrera(id),
    -- CHECK: Fechas de nacimiento válidas (no pueden nacer en el futuro)
    CONSTRAINT CK_Estudiante_FechaNac CHECK (fechaNac <= GETDATE()),
    -- CHECK: Validación básica de formato de correo electrónico
    CONSTRAINT CK_Estudiante_Email CHECK (email LIKE '%_@__%.__%')
);
GO

-- ==========================================
-- MÓDULO SEGURIDAD
-- ==========================================

CREATE TABLE Seguridad.Cargo(
    id INT IDENTITY(1,1),
    nombre NVARCHAR(60) NOT NULL,
    created_at DATETIME CONSTRAINT DF_Cargo_CreatedAt DEFAULT GETDATE(),
    update_at DATETIME NULL,
    delete_at DATETIME NULL,
    
    CONSTRAINT PK_Cargo PRIMARY KEY (id),
    CONSTRAINT UQ_Cargo_Nombre UNIQUE (nombre)
);
GO

CREATE TABLE Seguridad.usuario(
    idUsuario INT IDENTITY(1,1),
    cif NVARCHAR(8) NOT NULL,
    nombres NVARCHAR(60) NOT NULL,
    apellidos NVARCHAR(60) NOT NULL,
    fechaNac DATETIME NOT NULL,
    -- Modificado a NVARCHAR para permitir la restricción CHECK de longitud requerida por la tarea.
    pw NVARCHAR(256) NOT NULL, 
    email NVARCHAR(120) NOT NULL,
    idCargo INT NOT NULL, -- Nueva columna para relacionar Usuario con Cargo
    created_at DATETIME CONSTRAINT DF_Usuario_CreatedAt DEFAULT GETDATE(),
    update_at DATETIME NULL,
    delete_at DATETIME NULL,
    
    CONSTRAINT PK_Usuario PRIMARY KEY (idUsuario),
    CONSTRAINT UQ_Usuario_Cif UNIQUE (cif),
    CONSTRAINT UQ_Usuario_Email UNIQUE (email),
    -- FK: Relación entre Usuario y Cargo
    CONSTRAINT FK_Usuario_Cargo FOREIGN KEY (idCargo) REFERENCES Seguridad.Cargo(id),
    -- CHECK: Fechas válidas
    CONSTRAINT CK_Usuario_FechaNac CHECK (fechaNac <= GETDATE()),
    -- CHECK: Validación de correo
    CONSTRAINT CK_Usuario_Email CHECK (email LIKE '%_@__%.__%'),
    -- CHECK: Longitud mínima de contraseñas (ejemplo: mínimo 8 caracteres)
    CONSTRAINT CK_Usuario_Pw_Len CHECK (LEN(pw) >= 8) 
);
GO

-- ==========================================
-- PRUEBAS DE INSERCIÓN (TESTING)
-- ==========================================

-- 1. Insertando datos válidos (Debe ejecutarse sin problemas)
INSERT INTO Academico.Carrera (nombre, precio) 
VALUES ('Ingeniería de Sistemas', 150.00), ('Diseño Gráfico', 120.00);

INSERT INTO Academico.Estudiante (cif, nombres, apellidos, fechaNac, email, idCarrera) 
VALUES ('UAM12345', 'Carlos', 'Perez', '2005-05-20', 'carlos.perez@uam.edu', 1);

INSERT INTO Seguridad.Cargo (nombre) 
VALUES ('Administrador'), ('Cajero');

INSERT INTO Seguridad.usuario (cif, nombres, apellidos, fechaNac, pw, email, idCargo) 
VALUES ('USR98765', 'Maria', 'Gomez', '2000-10-15', 'Password123!', 'maria.g@empresa.com', 1);

PRINT 'INSERCIONES VALIDAS COMPLETADAS CON EXITO.';

/* =============================================================
EJEMPLOS DE FALLOS ESPERADOS (Descomenta para probar las restricciones)
=============================================================

-- FALLO: Precio menor o igual a cero
-- INSERT INTO Academico.Carrera (nombre, precio) VALUES ('Medicina', -50.00);

-- FALLO: Correo electrónico inválido (falta el @)
-- INSERT INTO Academico.Estudiante (cif, nombres, apellidos, fechaNac, email, idCarrera) 
-- VALUES ('UAM54321', 'Juan', 'Lopez', '2004-01-01', 'juanlopez.com', 1);

-- FALLO: Contraseña demasiado corta (menor a 8 caracteres)
-- INSERT INTO Seguridad.usuario (cif, nombres, apellidos, fechaNac, pw, email, idCargo) 
-- VALUES ('USR11111', 'Ana', 'Ruiz', '1998-02-02', '12345', 'ana@empresa.com', 2);
*/
