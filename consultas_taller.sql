-- ============================================================
-- Diseño de Consultas avanzadas SQL - BASE DE DATOS BIBLIOTECA
-- ============================================================

-- ============================================================
-- TABLAS DISPONIBLES EN LA BASE DE DATOS
-- ============================================================
-- Las tablas están definidas en library.sql y cargadas en library.db:
--
-- BookCategories: Categorías de libros (CategoryID, CategoryName, Description)
-- Books: Libros (BookID, Title, Author, Genre, PublicationYear, AvailableCopies, CategoryID)
-- Users: Usuarios (UserID, FirstName, LastName, Email, PhoneNumber)
-- Staff: Empleados (StaffID, FirstName, LastName, Role, Email)
-- Loans: Préstamos (LoanID, UserID, BookID, LoanDate, ReturnDate)
-- Reservations: Reservaciones (ReservationID, UserID, BookID, ReservationDate, Status)

-- ============================================================
-- SUBCONSULTAS DEL TALLER
-- ============================================================
-- Obtener los nombres y apellidos de los usuarios que han reservado un libro de la categoría "Fiction"
--
 SELECT FirstName, LastName
 FROM Users
 WHERE UserID IN (
     SELECT UserID
     FROM Reservations
     WHERE BookID IN (
         SELECT b.BookID
        FROM Books b
        INNER JOIN BookCategories c
         ON b.CategoryID = c.CategoryID
         WHERE c.CategoryName = 'Fiction'
    )
);
--
-- RESULTADO: Jack Anderson (único usuario que cumple la condición)


-- Mostrar el título y autor de los libros que están prestados (préstamos activos sin retorno)
--
SELECT DISTINCT B.Title, B.Author
 FROM Books B
 INNER JOIN Loans L ON B.BookID = L.BookID
 WHERE L.ReturnDate IS NULL;
--
-- RESULTADO:
-- To Kill a Mockingbird | Harper Lee
-- A Brief History of Time | Stephen Hawking
-- The Diary of a Young Girl | Anne Frank
-- Harry Potter and the Sorcerer's Stone | J.K. Rowling
-- Charlotte's Web | E.B. White

-- ============================================================
--  OPERADORES DE CONJUNTO
-- ============================================================
-- 

--Encontrar los títulos de los libros que han sido reservados, pero no prestados (no están en préstamos activos)
--
SELECT DISTINCT B.Title
FROM Books B
 INNER JOIN Reservations R ON B.BookID = R.BookID
 WHERE B.BookID NOT IN (
    SELECT L.BookID
    FROM Loans L
    WHERE L.ReturnDate IS NULL
 );
--
-- RESULTADO:
-- Sapiens: A Brief History of Humankind
-- The Innovators
-- Steve Jobs
-- The Girl with the Dragon Tattoo
-- Introduction to Algorithms


-- Encontrar los títulos de los libros que han sido prestados, pero no reservados (nunca han tenido reservaciones)
--
SELECT DISTINCT B.Title
FROM Books B
INNER JOIN Loans L ON B.BookID = L.BookID
WHERE L.ReturnDate IS NULL
AND B.BookID NOT IN (
    SELECT R.BookID
    FROM Reservations R
);
--
-- RESULTADO: No hay resultados (todos los libros prestados también tienen reservaciones)

-- ============================================================
--  EXPRESIONES CONDICIONALES
-- ============================================================
--  Mostrar un listado de todos los libros con un estado: "Disponible" si AvailableCopies > 0, o "Agotado" si no hay copias disponibles
--
SELECT Title, Author, CASE WHEN AvailableCopies > 0 THEN 'Disponible' ELSE 'Agotado' END AS Estado FROM Books;
--
-- RESULTADO:
-- To Kill a Mockingbird | Harper Lee | Disponible
-- Sapiens: A Brief History of Humankind | Yuval Noah Harari | Disponible
-- A Brief History of Time | Stephen Hawking | Disponible
-- The Innovators | Walter Isaacson | Disponible
-- The Diary of a Young Girl | Anne Frank | Disponible
-- Steve Jobs | Walter Isaacson | Disponible
-- Harry Potter and the Sorcerer's Stone | J.K. Rowling | Disponible
-- The Girl with the Dragon Tattoo | Stieg Larsson | Disponible
-- Charlotte's Web | E.B. White | Disponible
-- Introduction to Algorithms | Cormen et al. | Disponible


-- Mostrar los usuarios y clasifícalos como "Activo" si tienen libros prestados y "Sin actividad" si no
--
SELECT FirstName, LastName, CASE WHEN UserID IN (SELECT UserID FROM Loans WHERE ReturnDate IS NULL) THEN 'Activo' ELSE 'Sin actividad' END AS Estado FROM Users;
--
-- RESULTADO:
-- Alice Johnson | Activo
-- Bob Smith | Sin actividad
-- Carol Davis | Activo
-- David Garcia | Sin actividad
-- Eve Martinez | Activo
-- Frank Brown | Sin actividad
-- Grace Lee | Activo
-- Hank Wilson | Sin actividad
-- Ivy Taylor | Activo
-- Jack Anderson | Sin actividad

-- ============================================================
--  ANÁLISIS AGREGADO CON GROUP BY Y HAVING
-- ============================================================

-- Mostrar las categorías que tienen más de 3 libros en el catálogo
--
SELECT c.CategoryName, COUNT(b.BookID) as TotalLibros
FROM BookCategories c
INNER JOIN Books b ON c.CategoryID = b.CategoryID
GROUP BY c.CategoryID, c.CategoryName
HAVING COUNT(b.BookID) > 3;
--
-- RESULTADO: No hay resultados (cada categoría tiene exactamente 1 libro)


-- Mostrar los usuarios que tienen más de 2 libros reservados
--
SELECT u.FirstName, u.LastName, COUNT(r.ReservationID) as TotalReservaciones
FROM Users u
INNER JOIN Reservations r ON u.UserID = r.UserID
GROUP BY u.UserID, u.FirstName, u.LastName
HAVING COUNT(r.ReservationID) > 2;
--
-- RESULTADO: No hay resultados (cada usuario tiene exactamente 1 reservación)


-- ============================================================
--   INNER JOIN
-- ============================================================
-- Mostrar los nombres de usuarios y los títulos de los libros que han sido prestados
--
SELECT u.FirstName, u.LastName, b.Title
FROM Users u
INNER JOIN Loans l ON u.UserID = l.UserID
INNER JOIN Books b ON l.BookID = b.BookID
WHERE l.ReturnDate IS NULL;
--
-- RESULTADO:
-- Alice Johnson | To Kill a Mockingbird
-- Carol Davis | A Brief History of Time
-- Eve Martinez | The Diary of a Young Girl
-- Grace Lee | Harry Potter and the Sorcerer's Stone
-- Ivy Taylor | Charlotte's Web

-- Mostrar los nombres de usuarios y los títulos de los libros que han reservado
--
SELECT u.FirstName, u.LastName, b.Title
FROM Users u
INNER JOIN Reservations r ON u.UserID = r.UserID
INNER JOIN Books b ON r.BookID = b.BookID;
--
-- RESULTADO:
-- Alice Johnson | A Brief History of Time
-- Bob Smith | The Diary of a Young Girl
-- Carol Davis | Harry Potter and the Sorcerer's Stone
-- David Garcia | Charlotte's Web
-- Eve Martinez | Sapiens: A Brief History of Humankind
-- Frank Brown | The Innovators
-- Grace Lee | Steve Jobs
-- Hank Wilson | The Girl with the Dragon Tattoo
-- Ivy Taylor | Introduction to Algorithms
-- Jack Anderson | To Kill a Mockingbird

-- ============================================================
--   LEFT JOIN
-- ============================================================

-- Listar todos los libros junto con el nombre del usuario que los reservó, si es que existe una reserva
--
SELECT b.Title, u.FirstName || ' ' || u.LastName AS UsuarioReservado
FROM Books b
LEFT JOIN Reservations r ON b.BookID = r.BookID
LEFT JOIN Users u ON r.UserID = u.UserID;
--
-- RESULTADO:
-- To Kill a Mockingbird | Jack Anderson
-- Sapiens: A Brief History of Humankind | Eve Martinez
-- A Brief History of Time | Alice Johnson
-- The Innovators | Frank Brown
-- The Diary of a Young Girl | Bob Smith
-- Steve Jobs | Grace Lee
-- Harry Potter and the Sorcerer's Stone | Carol Davis
-- The Girl with the Dragon Tattoo | Hank Wilson
-- Charlotte's Web | David Garcia
-- Introduction to Algorithms | Ivy Taylor


-- Listar todos los usuarios junto con el título del libro prestado, si existe un préstamo
--
    SELECT u.FirstName, u.LastName, b.Title
FROM Users u
LEFT JOIN Loans l ON u.UserID = l.UserID
 LEFT JOIN Books b ON l.BookID = b.BookID
 WHERE l.ReturnDate IS NOT NULL;
--
-- RESULTADO:
-- Alice Johnson | To Kill a Mockingbird
-- Carol Davis | A Brief History of Time
-- Eve Martinez | The Diary of a Young Girl
-- Grace Lee | Harry Potter and the Sorcerer's Stone
-- Ivy Taylor | Charlotte's Web

-- ============================================================
--   RIGHT JOIN
-- ============================================================

-- Listar todos los libros junto con los nombres de los usuarios que los han reservado, incluyendo los libros que no tienen reservas
--
SELECT b.Title, u.FirstName || ' ' || u.LastName AS UsuarioReservado
FROM Books b
LEFT JOIN Reservations r ON b.BookID = r.BookID
LEFT JOIN Users u ON r.UserID = u.UserID;
--
-- RESULTADO:
-- To Kill a Mockingbird | Jack Anderson
-- Sapiens: A Brief History of Humankind | Eve Martinez
-- A Brief History of Time | Alice Johnson
-- The Innovators | Frank Brown
-- The Diary of a Young Girl | Bob Smith
-- Steve Jobs | Grace Lee
-- Harry Potter and the Sorcerer's Stone | Carol Davis
-- The Girl with the Dragon Tattoo | Hank Wilson
-- Charlotte's Web | David Garcia
-- Introduction to Algorithms | Ivy Taylor

-- Lista todos los usuarios junto con los títulos de los libros prestados, incluyendo los usuarios que no han realizado préstamos.

SELECT u.FirstName, u.LastName, b.Title
FROM Users u
LEFT JOIN Loans l ON u.UserID = l.UserID
LEFT JOIN Books b ON l.BookID = b.BookID;

--Resultado:

--Alice Johnson | To Kill a Mockingbird
--Bob Smith | Sapiens: A Brief History of Humankind
--Carol Davis | A Brief History of Time
--David Garcia | The Innovators
--Eve Martinez | The Diary of a Young Girl
--Frank Brown | Steve Jobs
--Grace Lee | Harry Potter and the Sorcerer's Stone
--Hank Wilson | The Girl with the Dragon Tattoo
--Ivy Taylor | Charlotte's Web
--Jack Anderson | Introduction to Algorithms

-- ============================================================
--   FUNCIONES ESPECIALIZADAS
-- ============================================================

-- Mostrar un listado de los títulos de los libros en mayúsculas.

SELECT UPPER(Title) AS TitleUpper
FROM Books;

-- RESULTADO:
-- TO KILL A MOCKINGBIRD
-- SAPIENS: A BRIEF HISTORY OF HUMANKIND
-- A BRIEF HISTORY OF TIME
-- THE INNOVATORS
-- THE DIARY OF A YOUNG GIRL
-- STEVE JOBS
-- HARRY POTTER AND THE SORCERER'S STONE
-- THE GIRL WITH THE DRAGON TATTOO
-- CHARLOTTE'S WEB
-- INTRODUCTION TO ALGORITHMS

-- Mostrar los nombres de los usuarios concatenados en un solo campo (Nombre Completo).

SELECT FirstName || ' ' || LastName AS NombreCompleto
FROM Users;

-- RESULTADO:
-- Alice Johnson
-- Bob Smith
-- Carol Davis
-- David Garcia
-- Eve Martinez
-- Frank Brown
-- Grace Lee
-- Hank Wilson
-- Ivy Taylor
-- Jack Anderson

-- ============================================================
--   FUNCIONES DE FECHA
-- ============================================================

-- Calcular el número de días que han pasado desde que se reservó cada libro.

SELECT b.Title,
       r.ReservationDate,
       CAST(julianday('now') - julianday(r.ReservationDate) AS INTEGER) AS DiasDesdeReserva
FROM Reservations r
INNER JOIN Books b ON r.BookID = b.BookID;

-- RESULTADO:

-- A Brief History of Time | 2024-11-01 | 532
-- The Diary of a Young Girl | 2024-11-02 | 531
-- Harry Potter and the Sorcerer's Stone | 2024-11-03 | 530
-- Charlotte's Web | 2024-11-04 | 529
-- Sapiens: A Brief History of Humankind | 2024-11-05 | 528
-- The Innovators | 2024-11-06 | 527
-- Steve Jobs | 2024-11-07 | 526
-- The Girl with the Dragon Tattoo | 2024-11-08 | 525
-- Introduction to Algorithms | 2024-11-09 | 524
-- To Kill a Mockingbird | 2024-11-10 | 523


-- Mostrar los préstamos que están pendientes de devolución (ReturnDate es NULL).

SELECT u.FirstName, u.LastName, b.Title
FROM Users u
INNER JOIN Loans l ON u.UserID = l.UserID
INNER JOIN Books b ON l.BookID = b.BookID
WHERE l.ReturnDate IS NULL;

-- RESULTADO:

-- 1 | Alice Johnson | To Kill a Mockingbird | 2024-11-01 | None
-- 3 | Carol Davis | A Brief History of Time | 2024-11-03 | None
-- 5 | Eve Martinez | The Diary of a Young Girl | 2024-11-05 | None
-- 7 | Grace Lee | Harry Potter and the Sorcerer's Stone | 2024-11-07 | None
-- 9 | Ivy Taylor | Charlotte's Web | 2024-11-09 | None

-- ============================================================
--    FUNCIONES DE AGREGACIÓN
-- ============================================================

-- Calcular el total de copias disponibles para cada categoría 

SELECT c.CategoryName,
       SUM(b.AvailableCopies) AS TotalCopiasDisponibles
FROM BookCategories c
INNER JOIN Books b ON c.CategoryID = b.CategoryID
GROUP BY c.CategoryName;

-- RESULTADO:
-- Biography | 4
-- Children | 7
-- Education | 3
-- Fantasy | 6
-- Fiction | 5
-- History | 3
-- Mystery | 2
-- Non-fiction | 3
-- Science | 4
-- Technology | 2


--  Encontrar el número total de libros prestados por cada usuario.

SELECT u.FirstName || ' ' || u.LastName AS Usuario,
       COUNT(l.LoanID) AS TotalPrestamos
FROM Users u
INNER JOIN Loans l ON u.UserID = l.UserID
GROUP BY u.UserID, u.FirstName, u.LastName;

-- RESULTADO:
-- Alice Johnson | 1
-- Bob Smith | 1
-- Carol Davis | 1
-- David Garcia | 1
-- Eve Martinez | 1
-- Frank Brown | 1
-- Grace Lee | 1
-- Hank Wilson | 1
-- Ivy Taylor | 1
-- Jack Anderson | 1