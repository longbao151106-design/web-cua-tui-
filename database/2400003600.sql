-- Mộc Trà Sữa | Cài mới trên SQL Server 2019+ (localhost)
-- Chạy cả tệp trong SSMS. Không dùng trên hosting hoặc DB đang có dữ liệu.
USE [master];
GO
IF DB_ID(N'2400003600') IS NULL
    EXEC(N'CREATE DATABASE [2400003600]');
GO
USE [2400003600];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'2400003600'
    THROW 50001, N'Hãy kết nối đúng database 2400003600.', 1;

BEGIN TRY
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped = 0)
        THROW 50002, N'Database đã có bảng. Không ghi đè hoặc xóa dữ liệu.', 1;

    CREATE TABLE dbo.Categories (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Categories PRIMARY KEY,
        Name nvarchar(80) NOT NULL
    );

    CREATE TABLE dbo.Products (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Products PRIMARY KEY,
        Name nvarchar(150) NOT NULL,
        Description nvarchar(2000) NOT NULL,
        Price decimal(18,2) NOT NULL,
        CategoryId int NOT NULL,
        Color nvarchar(20) NOT NULL,
        Badge nvarchar(40) NULL,
        IsActive bit NOT NULL,
        CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryId)
            REFERENCES dbo.Categories(Id) ON DELETE CASCADE
    );
    CREATE INDEX IX_CategoryId ON dbo.Products (CategoryId);

    CREATE TABLE dbo.Customers (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Customers PRIMARY KEY,
        Name nvarchar(100) NOT NULL,
        Email nvarchar(150) NOT NULL,
        PasswordHash nvarchar(300) NOT NULL
    );
    CREATE UNIQUE INDEX IX_Email ON dbo.Customers (Email);

    CREATE TABLE dbo.Orders (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Orders PRIMARY KEY,
        CustomerId int NOT NULL,
        CustomerName nvarchar(100) NOT NULL,
        CreatedAt datetime NOT NULL,
        PaymentStatus nvarchar(40) NOT NULL,
        Total decimal(18,2) NOT NULL,
        CheckoutToken nvarchar(64) NOT NULL,
        CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerId)
            REFERENCES dbo.Customers(Id) ON DELETE CASCADE
    );
    CREATE INDEX IX_CustomerId ON dbo.Orders (CustomerId);
    CREATE UNIQUE INDEX IX_CheckoutToken ON dbo.Orders (CheckoutToken);

    CREATE TABLE dbo.OrderDetails (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrderDetails PRIMARY KEY,
        OrderId int NOT NULL,
        ProductId int NOT NULL,
        ProductName nvarchar(150) NOT NULL,
        UnitPrice decimal(18,2) NOT NULL,
        Quantity int NOT NULL,
        CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderId)
            REFERENCES dbo.Orders(Id) ON DELETE CASCADE,
        CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (ProductId)
            REFERENCES dbo.Products(Id)
    );
    CREATE INDEX IX_OrderId ON dbo.OrderDetails (OrderId);
    CREATE INDEX IX_ProductId ON dbo.OrderDetails (ProductId);

    SET IDENTITY_INSERT dbo.Categories ON;
    INSERT dbo.Categories (Id, Name)
    VALUES (1, N'Trà sữa'), (2, N'Trà trái cây'), (3, N'Mộc đặc biệt');
    SET IDENTITY_INSERT dbo.Categories OFF;

    SET IDENTITY_INSERT dbo.Products ON;
    INSERT dbo.Products (Id, Name, Price, CategoryId, Color, Badge, Description, IsActive)
    VALUES
        (1, N'Trà sữa ô long', 39000, 1, N'oolong', N'Bán chạy', N'Ô long rang thơm dịu từ những lá trà chọn lọc, hòa cùng sữa béo nhẹ và trân châu đen mềm dẻo. Vị trà rõ, hậu ngọt thanh. Phục vụ lạnh, ly 500 ml. Thành phần có sữa; trân châu đã bao gồm trong giá.', 1),
        (2, N'Matcha sữa tươi', 49000, 3, N'matcha', N'Mộc yêu thích', N'Matcha xanh mượt quyện cùng sữa tươi, giữ lại vị chát nhẹ đặc trưng và hương trà thanh khiết. Phục vụ lạnh, ly 500 ml. Thành phần có sữa; trân châu đã bao gồm trong giá.', 1),
        (3, N'Trà sữa khoai môn', 45000, 1, N'taro', N'', N'Khoai môn thơm bùi kết hợp cùng nền trà đen và sữa, tạo nên một ly trà tím nhẹ, béo vừa và dễ uống. Phục vụ lạnh, ly 500 ml. Thành phần có sữa; trân châu đã bao gồm trong giá.', 1),
        (4, N'Sữa tươi đường đen', 45000, 3, N'brown', N'Đậm vị', N'Sữa tươi mát lành cùng đường đen nấu thơm và trân châu dẻo. Những vệt đường đen hòa dần vào sữa cho vị ngọt tròn đầy. Phục vụ lạnh, ly 500 ml. Thành phần có sữa.', 1),
        (5, N'Trà đào cam sả', 42000, 2, N'peach', N'Thanh mát', N'Trà lài thanh nhẹ, đào thơm, lát cam tươi và hương sả dịu. Một lựa chọn tươi mát cho buổi chiều nhiều nắng. Phục vụ lạnh, ly 500 ml. Không chứa sữa; không kèm trân châu.', 1),
        (6, N'Trà sữa lài', 35000, 1, N'jasmine', N'', N'Hương hoa lài dịu dàng trong nền trà xanh, kết hợp sữa mềm mịn và trân châu đen. Vị nhẹ, thơm và thanh. Phục vụ lạnh, ly 500 ml. Thành phần có sữa; trân châu đã bao gồm trong giá.', 1);
    SET IDENTITY_INSERT dbo.Products OFF;

    -- Tài khoản demo đã công bố trong README; chỉ dùng để chạy thử.
    INSERT dbo.Customers (Name, Email, PasswordHash)
    VALUES (N'Khách của Mộc', N'demo@trasuamoc.vn', N'100000.1GH941HYlww3LQvD797Txw==.z1D5FtsQa2Qs8ryRuIHxkoMAVYAg9M++M+FlgN5kMU0=');

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
