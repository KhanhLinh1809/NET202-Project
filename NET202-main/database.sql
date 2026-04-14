/* 
   SQL Script for Bread & Brew Project (NET202 - ASM)
   Updated based on user's provided schema.
*/

USE [master]
GO

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'HAYUU')
BEGIN
    CREATE DATABASE [HAYUU]
END
GO

USE [HAYUU]
GO

-- ========================================================
-- SCRIPT TẠO CẤU TRÚC CƠ SỞ DỮ LIỆU (BREAD & BREW)
-- ========================================================

-- 1. BẢNG NGƯỜI DÙNG (User)
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[User]') AND type in (N'U'))
BEGIN
CREATE TABLE [User] (
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) NOT NULL,
    Password NVARCHAR(255) NOT NULL,
    Phone NVARCHAR(20) NULL,
    Address NVARCHAR(255) NULL,
    Avatar NVARCHAR(255) NULL,
    Role INT NOT NULL,
    Status NVARCHAR(50) NOT NULL,
    CreatedAt DATETIME2 NOT NULL
);
END
GO

-- 2. BẢNG MÃ GIẢM GIÁ (Voucher)
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Voucher]') AND type in (N'U'))
BEGIN
CREATE TABLE [Voucher] (
    VoucherId INT IDENTITY(1,1) PRIMARY KEY,
    Code NVARCHAR(50) NOT NULL,
    Name NVARCHAR(200) NULL,
    DiscountType INT NOT NULL,
    DiscountValue DECIMAL(18,2) NOT NULL,
    MinOrderValue DECIMAL(18,2) NOT NULL,
    UsageLimit INT NOT NULL,
    UsedCount INT NOT NULL,
    StartDate DATETIME2 NOT NULL,
    EndDate DATETIME2 NOT NULL,
    Status NVARCHAR(50) NOT NULL
);
END
GO

-- 3. BẢNG DANH MỤC SẢN PHẨM (Category)
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Category]') AND type in (N'U'))
BEGIN
CREATE TABLE [Category] (
    CategoryId INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(500) NULL,
    Image NVARCHAR(255) NULL,
    Status NVARCHAR(50) NOT NULL
);
END
GO

-- 4. BẢNG SẢN PHẨM (Product)
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Product]') AND type in (N'U'))
BEGIN
CREATE TABLE [Product] (
    ProductId INT IDENTITY(1,1) PRIMARY KEY,
    CategoryId INT NOT NULL,
    ProductName NVARCHAR(150) NOT NULL,
    Description NVARCHAR(1000) NULL,
    Price DECIMAL(18,2) NOT NULL,
    Image NVARCHAR(255) NULL,
    Stock INT NOT NULL,
    Unit NVARCHAR(50) NULL,
    Status NVARCHAR(50) NOT NULL,
    CreatedAt DATETIME2 NOT NULL,
    UpdatedAt DATETIME2 NOT NULL,
    CONSTRAINT FK_Product_Category FOREIGN KEY (CategoryId) 
        REFERENCES [Category](CategoryId) ON DELETE CASCADE
);
END
GO

-- 5. BẢNG ĐƠN HÀNG (Order)
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Order]') AND type in (N'U'))
BEGIN
CREATE TABLE [Order] (
    OrderId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,
    VoucherId INT NULL,
    OrderType INT NOT NULL,
    OrderStatus INT NOT NULL,
    PaymentMethod INT NOT NULL,
    PaymentStatus INT NOT NULL,
    TotalAmount DECIMAL(18,2) NOT NULL,
    DiscountAmount DECIMAL(18,2) NOT NULL,
    FinalAmount DECIMAL(18,2) NOT NULL,
    ShippingAddress NVARCHAR(500) NULL,
    PhoneNumber NVARCHAR(20) NULL,
    Note NVARCHAR(500) NULL,
    CancelReason NVARCHAR(500) NULL,
    CreatedAt DATETIME2 NOT NULL,
    CONSTRAINT FK_Order_User FOREIGN KEY (UserId) 
        REFERENCES [User](UserId) ON DELETE NO ACTION,
    CONSTRAINT FK_Order_Voucher FOREIGN KEY (VoucherId) 
        REFERENCES [Voucher](VoucherId) ON DELETE NO ACTION
);
END
GO

-- 6. BẢNG CHI TIẾT ĐƠN HÀNG (OrderDetail)
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[OrderDetail]') AND type in (N'U'))
BEGIN
CREATE TABLE [OrderDetail] (
    OrderDetailId INT IDENTITY(1,1) PRIMARY KEY,
    OrderId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL,
    Price DECIMAL(18,2) NOT NULL,
    CONSTRAINT FK_OrderDetail_Order FOREIGN KEY (OrderId) 
        REFERENCES [Order](OrderId) ON DELETE CASCADE,
    CONSTRAINT FK_OrderDetail_Product FOREIGN KEY (ProductId)
REFERENCES [Product](ProductId) ON DELETE CASCADE
);
END
GO

-- 7. BẢNG GIỎ HÀNG (Cart)
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Cart]') AND type in (N'U'))
BEGIN
CREATE TABLE [Cart] (
    CartId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL,
    CONSTRAINT FK_Cart_User FOREIGN KEY (UserId) 
        REFERENCES [User](UserId) ON DELETE NO ACTION,
    CONSTRAINT FK_Cart_Product FOREIGN KEY (ProductId) 
        REFERENCES [Product](ProductId) ON DELETE CASCADE
);
END
GO

-- 8. BẢNG ĐÁNH GIÁ (Review)
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Review]') AND type in (N'U'))
BEGIN
CREATE TABLE [Review] (
    ReviewId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,
    ProductId INT NOT NULL,
    OrderId INT NULL,
    Rating INT NOT NULL,
    Comment NVARCHAR(1000) NULL,
    Image NVARCHAR(255) NULL,
    AdminReply NVARCHAR(1000) NULL,
    Status INT NOT NULL,
    CreatedAt DATETIME2 NOT NULL,
    CONSTRAINT FK_Review_User FOREIGN KEY (UserId) 
        REFERENCES [User](UserId) ON DELETE NO ACTION,
    CONSTRAINT FK_Review_Product FOREIGN KEY (ProductId) 
        REFERENCES [Product](ProductId) ON DELETE CASCADE,
    CONSTRAINT FK_Review_Order FOREIGN KEY (OrderId) 
        REFERENCES [Order](OrderId) ON DELETE NO ACTION
);
END
GO

-- =============================================
-- SEED DATA (Dữ liệu mẫu)
-- =============================================

-- Seed Admin Account (admin@gmail.com / 123)
IF NOT EXISTS (SELECT * FROM [User] WHERE Email = 'admin@gmail.com')
BEGIN
    INSERT INTO [User] (FullName, Email, Password, Role, Status, CreatedAt)
    VALUES (N'Administrator', 'admin@gmail.com', '123', 2, 'Active', GETDATE())
END
GO
