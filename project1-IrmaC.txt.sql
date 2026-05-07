--***irma chernitsky***


IF DB_ID('BookStoreDB') IS NULL      -- אם מסד הנתונים לא קיים, ליצור אותו
    CREATE DATABASE BookStoreDB;
GO
USE BookStoreDB;
GO

-- מוחק טבלאות קיימות כדי שלא יהיו שגיאות קשרים (FK)
IF OBJECT_ID('dbo.Orders','U')    IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID('dbo.Books','U')     IS NOT NULL DROP TABLE dbo.Books;
IF OBJECT_ID('dbo.Customers','U') IS NOT NULL DROP TABLE dbo.Customers;
IF OBJECT_ID('dbo.Authors','U')   IS NOT NULL DROP TABLE dbo.Authors;
IF OBJECT_ID('dbo.Genres','U')    IS NOT NULL DROP TABLE dbo.Genres;
GO

-- טבלת סופרים: שמות, תאריך לידה וארץ
IF OBJECT_ID('dbo.Authors','U') IS NOT NULL DROP TABLE dbo.Authors;
CREATE TABLE dbo.Authors
(
    AuthorID     INT IDENTITY(1,1) PRIMARY KEY,
    FirstName    VARCHAR(40)  NOT NULL,
    LastName     VARCHAR(40)  NOT NULL,
    BirthDate    DATE         NULL,
    Country      VARCHAR(40)  NULL,
    CONSTRAINT UQ_Authors_Name UNIQUE (FirstName, LastName)
)

-- טבלת ז’אנרים: סוגי ספרים
IF OBJECT_ID('dbo.Genres','U') IS NOT NULL DROP TABLE dbo.Genres;
CREATE TABLE dbo.Genres
(
    GenreID     INT IDENTITY(1,1) PRIMARY KEY,
    GenreName   VARCHAR(40) NOT NULL UNIQUE
)

-- טבלת ספרים: שם, מחבר, ז’אנר, שנת פרסום 
IF OBJECT_ID('dbo.Books','U') IS NOT NULL DROP TABLE dbo.Books;
CREATE TABLE dbo.Books
(
    BookID       INT IDENTITY(1,1) PRIMARY KEY,
    Title        VARCHAR(120) NOT NULL,
    AuthorID     INT NOT NULL,
    GenreID      INT NOT NULL,
    PublishYear  SMALLINT NULL,
    ISBN         VARCHAR(20) NULL UNIQUE,
    Price        MONEY NOT NULL,
    Stock        INT NOT NULL DEFAULT(0),
    CONSTRAINT CK_Books_Price_Positive CHECK (Price > 0),
    CONSTRAINT CK_Books_Stock_NonNeg   CHECK (Stock >= 0),
    CONSTRAINT FK_Books_Authors  FOREIGN KEY (AuthorID) REFERENCES dbo.Authors(AuthorID),
    CONSTRAINT FK_Books_Genres   FOREIGN KEY (GenreID)  REFERENCES dbo.Genres(GenreID)
)
CREATE INDEX IX_Books_Author  ON dbo.Books(AuthorID)
CREATE INDEX IX_Books_Genre   ON dbo.Books(GenreID)

-- טבלת לקוחות
IF OBJECT_ID('dbo.Customers','U') IS NOT NULL DROP TABLE dbo.Customers;
CREATE TABLE dbo.Customers
(
    CustomerID  INT IDENTITY(1,1) PRIMARY KEY,
    FirstName   VARCHAR(40) NOT NULL,
    LastName    VARCHAR(40) NOT NULL,
    Email       VARCHAR(80) NOT NULL UNIQUE,
    Phone       VARCHAR(25) NULL,
    City        VARCHAR(40) NULL,
    Region      VARCHAR(40) NULL,
    Country     VARCHAR(40) NULL
)


-- טבלת הזמנות
IF OBJECT_ID('dbo.Orders','U') IS NOT NULL DROP TABLE dbo.Orders;
CREATE TABLE dbo.Orders
(
    OrderID     INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID  INT NOT NULL,
    BookID      INT NOT NULL,
    Quantity    INT NOT NULL DEFAULT(1),
    UnitPrice   MONEY NOT NULL,           
    OrderDate   DATE  NOT NULL DEFAULT (CAST(GETDATE() AS DATE)),
    CONSTRAINT CK_Orders_Qty_Positive CHECK (Quantity > 0),
    CONSTRAINT CK_Orders_Price_Pos    CHECK (UnitPrice > 0),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
    CONSTRAINT FK_Orders_Books     FOREIGN KEY (BookID)     REFERENCES dbo.Books(BookID)
)
CREATE INDEX IX_Orders_Customer ON dbo.Orders(CustomerID)
CREATE INDEX IX_Orders_Book     ON dbo.Orders(BookID)
CREATE INDEX IX_Orders_Date     ON dbo.Orders(OrderDate)


INSERT dbo.Authors (FirstName, LastName, BirthDate, Country) VALUES
('George','Orwell','1903-06-25','UK'),
('Jane','Austen','1775-12-16','UK'),
('Haruki','Murakami','1949-01-12','Japan'),
('J.K.','Rowling','1965-07-31','UK'),
('Yuval','Harari','1976-02-24','Israel'),
('Agatha','Christie','1890-09-15','UK'),
('Dan','Brown','1964-06-22','USA'),
('Stephen','King','1947-09-21','USA'),
('Margaret','Atwood','1939-11-18','Canada'),
('Isaac','Asimov','1920-01-02','USA'),
('Ernest','Hemingway','1899-07-21','USA'),
('Arthur','Clarke','1917-12-16','UK'),
('Neil','Gaiman','1960-11-10','UK'),
('Sally','Rooney','1991-02-20','Ireland'),
('Colleen','Hoover','1979-12-11','USA'),
('Hanya','Yanagihara','1974-09-20','USA'),
('Tara','Westover','1986-09-30','USA'),
('Michelle','Obama','1964-01-17','USA'),
('Fredrik','Backman','1981-06-02','Sweden'),
('Jojo','Moyes','1969-08-04','UK')

INSERT dbo.Genres (GenreName) VALUES
('Fiction'),('Fantasy'),('Sci-Fi'),('Non-Fiction'),('Romance'),('Thriller'),('History'),('Children')

INSERT dbo.Books (Title, AuthorID, GenreID, PublishYear, ISBN, Price, Stock) VALUES
('1984',                        1, 1, 1949, '9780451524935', 45.00, 30),
('Animal Farm',                 1, 1, 1945, '9780451526342', 35.00, 25),
('Pride and Prejudice',         2, 5, 1813, '9780141199078', 55.00, 18),
('Kafka on the Shore',          3, 1, 2002, '9781400079278', 79.00, 20),
('Harry Potter and the Stone',  4, 2, 1997, '9780747532699', 89.00, 40),
('Sapiens',                     5, 4, 2011, '9780099590088', 95.00, 22),
('Murder on the Orient Express',6, 6, 1934, '9780007119318', 48.00, 16),
('The Da Vinci Code',           7, 6, 2003, '9780307474278', 72.00, 24),
('The Shining',                 8, 6, 1977, '9780307743657', 65.00, 21),
('The Handmaid''s Tale',        9, 1, 1985, '9780385490818', 59.00, 15),
('Foundation',                 10, 3, 1951, '9780553293357', 58.00, 14),
('The Old Man and the Sea',    11, 1, 1952, '9780684801223', 39.00, 12),
('Childhood''s End',           12, 3, 1953, '9780345347954', 54.00, 10),
('American Gods',              13, 2, 2001, '9780062572233', 69.00, 19),
('Normal People',              14, 5, 2018, '9780571334650', 64.00, 11),
('It Ends with Us',            15, 5, 2016, '9781501110368', 62.00, 13),
('A Little Life',              16, 1, 2015, '9780804172707', 92.00,  9),
('Educated',                   17, 4, 2018, '9780399590504', 85.00, 17),
('Becoming',                   18, 4, 2018, '9781524763138', 98.00, 20),
('A Man Called Ove',           19, 1, 2012, '9781476738024', 57.00, 18),
('Me Before You',              20, 5, 2012, '9780143124541', 56.00, 15)

INSERT dbo.Customers (FirstName, LastName, Email, Phone, City, Country) VALUES
('Noa','Levi','noa@example.com','050-1111111','Tel Aviv','Israel'),
('Dan','Cohen','dan@example.com','052-2222222','Haifa','Israel'),
('Maya','Bar','maya@example.com','053-3333333','Jerusalem','Israel'),
('Roni','Shalev','roni@example.com','054-4444444','Ramat Gan','Israel'),
('Eli','Peretz','eli@example.com','055-5555555','Beer Sheva','Israel'),
('Yael','Aviv','yael@example.com','056-6666666','Ashdod','Israel'),
('Omer','Tal','omer@example.com','057-7777777','Eilat','Israel'),
('Gal','Levi','gal@example.com','058-8888888','Netanya','Israel'),
('Shira','Katz','shira@example.com','059-9999999','Herzliya','Israel'),
('Itai','Mor','itai@example.com','050-1010101','Holon','Israel'),
('Dana','Weiss','dana@example.com','051-2020202','Rishon Lezion','Israel'),
('Nir','Barak','nir@example.com','052-3030303','Petah Tikva','Israel'),
('Aviv','Sharon','aviv@example.com','053-4040404','Haifa','Israel')


INSERT dbo.Orders (CustomerID, BookID, Quantity, UnitPrice, OrderDate) VALUES
(1, 1, 1, 45.00, '2025-08-01'),
(1, 3, 2, 79.90, '2025-08-02'),
(2, 4, 1, 95.00, '2025-08-02'),
(3, 2, 1, 35.00, '2025-08-03'),
(4, 1, 1, 45.00, '2025-08-04'),
(5, 3, 2, 79.90, '2025-08-04'),
(6, 5, 1, 55.00, '2025-08-05'),
(7, 2, 3, 35.00, '2025-08-06'),
(8, 4, 1, 95.00, '2025-08-06'),
(9, 1, 2, 45.00, '2025-08-07'),
(10, 5, 1, 55.00, '2025-08-07'),
(4, 3, 1, 79.90, '2025-08-08'),
(5, 2, 2, 35.00, '2025-08-08'),
(6, 4, 1, 95.00, '2025-08-09')
