-- База даних «Салон краси»

-- Скрипт для створення нової порожньої бази. Не запускати поверх чинної бази.

-- 1. Створення бази даних
CREATE DATABASE BeautySalonCourse_v2;
GO

USE BeautySalonCourse_v2;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- 2. Створення таблиць, ключів та обмежень
CREATE TABLE dbo.Clients (
    ClientID int IDENTITY(1,1) NOT NULL,
    LastName nvarchar(60) NOT NULL,
    FirstName nvarchar(60) NOT NULL,
    MiddleName nvarchar(60) NULL,
    Phone nvarchar(20) NOT NULL,
    Email nvarchar(100) NULL,
    BonusBalance decimal(10,2) NOT NULL DEFAULT 0,
    PRIMARY KEY (ClientID),
    UNIQUE (Phone),
    CHECK (BonusBalance >= 0)
);

CREATE TABLE dbo.Employees (
    EmployeeID int IDENTITY(1,1) NOT NULL,
    LastName nvarchar(60) NOT NULL,
    FirstName nvarchar(60) NOT NULL,
    MiddleName nvarchar(60) NULL,
    Phone nvarchar(20) NULL,
    Email nvarchar(100) NULL,
    PRIMARY KEY (EmployeeID)
);

CREATE TABLE dbo.Specializations (
    SpecializationID int IDENTITY(1,1) NOT NULL,
    SpecializationName nvarchar(100) NOT NULL,
    PRIMARY KEY (SpecializationID),
    UNIQUE (SpecializationName)
);

CREATE TABLE dbo.VisitStatuses (
    StatusID int IDENTITY(1,1) NOT NULL,
    StatusName nvarchar(50) NOT NULL,
    PRIMARY KEY (StatusID),
    UNIQUE (StatusName)
);

CREATE TABLE dbo.EmployeeSpecializations (
    EmployeeID int NOT NULL,
    SpecializationID int NOT NULL,
    PRIMARY KEY (EmployeeID, SpecializationID),
    FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees(EmployeeID),
    FOREIGN KEY (SpecializationID) REFERENCES dbo.Specializations(SpecializationID)
);

CREATE TABLE dbo.Services (
    ServiceID int IDENTITY(1,1) NOT NULL,
    ServiceName nvarchar(100) NOT NULL,
    Category nvarchar(100) NOT NULL,
    EstimatedDurationMinute int NOT NULL,
    BasePrice decimal(10,2) NOT NULL,
    SpecializationID int NOT NULL,
    PRIMARY KEY (ServiceID),
    FOREIGN KEY (SpecializationID) REFERENCES dbo.Specializations(SpecializationID),
    CHECK (BasePrice >= 0),
    CHECK (EstimatedDurationMinute > 0)
);

CREATE TABLE dbo.EmployeeSchedules (
    ScheduleID int IDENTITY(1,1) NOT NULL,
    EmployeeID int NOT NULL,
    WorkDate date NOT NULL,
StartTime time(0) NOT NULL,
    EndTime time(0) NOT NULL,
    PRIMARY KEY (ScheduleID),
    FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees(EmployeeID),
    CHECK (EndTime > StartTime)
);

CREATE TABLE dbo.Appointments (
    AppointmentID int IDENTITY(1,1) NOT NULL,
    ClientID int NOT NULL,
    EmployeeID int NOT NULL,
    ServiceID int NOT NULL,
    StatusID int NOT NULL,
    VisitDateTime datetime2(0) NOT NULL,
    AgreedPrice decimal(10,2) NOT NULL,
    PlannedDurationMinute int NOT NULL,
    PRIMARY KEY (AppointmentID),
    FOREIGN KEY (ClientID) REFERENCES dbo.Clients(ClientID),
    FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees(EmployeeID),
    FOREIGN KEY (ServiceID) REFERENCES dbo.Services(ServiceID),
    FOREIGN KEY (StatusID) REFERENCES dbo.VisitStatuses(StatusID),
    CHECK (AgreedPrice >= 0),
    CHECK (PlannedDurationMinute > 0)
);

CREATE TABLE dbo.Payments (
    PaymentID int IDENTITY(1,1) NOT NULL,
    AppointmentID int NOT NULL,
    Amount decimal(10,2) NOT NULL,
    PaymentDateTime datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    PaymentMethod nvarchar(50) NOT NULL,
    PRIMARY KEY (PaymentID),
    FOREIGN KEY (AppointmentID) REFERENCES dbo.Appointments(AppointmentID),
    CHECK (Amount > 0)
);

GO

-- 3. Заповнення таблиць тестовими даними
SET XACT_ABORT ON;
BEGIN TRY
BEGIN TRANSACTION;
    -- Clients
    SET IDENTITY_INSERT dbo.Clients ON;
    INSERT INTO dbo.Clients
        (ClientID, LastName, FirstName, MiddleName, Phone, Email, BonusBalance)
    VALUES
        (1, N'Коваль', N'Олена', N'Іванівна', N'+380990000001', N'olena@example.com', 150.00),
        (2, N'Петренко', N'Марія', N'Олегівна', N'+380990000002', N'maria@example.com',
         100.00),
        (3, N'Шевчук', N'Андрій', N'Петрович', N'+380990000003', N'andrii@example.com', 50.00),
        (4, N'Мельник', N'Софія', N'Андріївна', N'+380990000004', N'sofia@example.com', 75.00),
        (5, N'Бондар', N'Максим', N'Васильович', N'+380990000005', N'maksym@example.com',
         0.00);
    SET IDENTITY_INSERT dbo.Clients OFF;
    -- Employees
    SET IDENTITY_INSERT dbo.Employees ON;
    INSERT INTO dbo.Employees
        (EmployeeID, LastName, FirstName, MiddleName, Phone, Email)
    VALUES
        (1, N'Ковальчук', N'Ірина', N'Ігорівна', N'+380990000011', N'iryna@example.com'),
        (2, N'Савчук', N'Наталія', N'Петрівна', N'+380990000012', N'natalia@example.com'),
        (3, N'Бойко', N'Оксана', N'Василівна', N'+380990000013', N'oksana@example.com'),
        (4, N'Мельничук', N'Анна', N'Олегівна', N'+380990000014', N'anna@example.com'),
        (5, N'Гриценко', N'Марія', N'Іванівна', N'+380990000015', N'master.maria@example.com');
    SET IDENTITY_INSERT dbo.Employees OFF;
    -- Specializations
SET IDENTITY_INSERT dbo.Specializations ON;
    INSERT INTO dbo.Specializations
        (SpecializationID, SpecializationName)
    VALUES
        (4, N'Косметолог'),
        (5, N'Майстер брів та вій'),
        (2, N'Майстер манікюру'),
        (3, N'Майстер педикюру'),
        (1, N'Перукар');
    SET IDENTITY_INSERT dbo.Specializations OFF;
    -- VisitStatuses
    SET IDENTITY_INSERT dbo.VisitStatuses ON;
    INSERT INTO dbo.VisitStatuses
        (StatusID, StatusName)
    VALUES
        (2, N'Виконано'),
        (1, N'Заплановано'),
        (4, N'Не з’явився'),
        (3, N'Скасовано');
    SET IDENTITY_INSERT dbo.VisitStatuses OFF;
    -- EmployeeSpecializations
    INSERT INTO dbo.EmployeeSpecializations
        (EmployeeID, SpecializationID)
    VALUES
        (1, 1),
        (2, 2),
        (2, 3),
        (3, 4),
        (3, 5),
        (4, 1),
        (5, 2);
    -- Services
    SET IDENTITY_INSERT dbo.Services ON;
    INSERT INTO dbo.Services
        (ServiceID, ServiceName, Category, EstimatedDurationMinute, BasePrice,
         SpecializationID)
VALUES
        (1, N'Жіноча стрижка', N'Перукарські послуги', 60, 550.00, 1),
        (2, N'Чоловіча стрижка', N'Перукарські послуги', 30, 350.00, 1),
        (3, N'Фарбування волосся', N'Перукарські послуги', 90, 1200.00, 1),
        (4, N'Манікюр', N'Догляд за нігтями', 60, 450.00, 2),
        (5, N'Манікюр з покриттям', N'Догляд за нігтями', 90, 650.00, 2),
        (6, N'Педикюр', N'Догляд за нігтями', 60, 600.00, 3),
        (7, N'Чистка обличчя', N'Косметологія', 60, 800.00, 4),
        (8, N'Доглядова маска', N'Косметологія', 30, 450.00, 4),
        (9, N'Корекція брів', N'Брови та вії', 30, 300.00, 5),
        (10, N'Ламінування вій', N'Брови та вії', 60, 350.00, 5);
    SET IDENTITY_INSERT dbo.Services OFF;
    -- EmployeeSchedules
    SET IDENTITY_INSERT dbo.EmployeeSchedules ON;
    INSERT INTO dbo.EmployeeSchedules
        (ScheduleID, EmployeeID, WorkDate, StartTime, EndTime)
    VALUES
        (1, 1, '2026-11-24', '09:00:00', '18:00:00'),
        (2, 1, '2026-11-25', '09:00:00', '18:00:00'),
        (3, 1, '2026-12-01', '09:00:00', '18:00:00'),
        (4, 1, '2026-12-02', '09:00:00', '18:00:00'),
        (5, 2, '2026-11-24', '09:00:00', '18:00:00'),
        (6, 2, '2026-11-25', '09:00:00', '18:00:00'),
        (7, 2, '2026-12-01', '09:00:00', '18:00:00'),
        (8, 2, '2026-12-02', '09:00:00', '18:00:00'),
        (9, 3, '2026-11-24', '09:00:00', '18:00:00'),
        (10, 3, '2026-11-25', '09:00:00', '18:00:00'),
        (11, 3, '2026-12-01', '09:00:00', '18:00:00'),
        (12, 3, '2026-12-02', '09:00:00', '18:00:00'),
        (13, 4, '2026-11-24', '09:00:00', '18:00:00'),
        (14, 4, '2026-11-25', '09:00:00', '18:00:00'),
        (15, 4, '2026-12-01', '09:00:00', '18:00:00'),
        (16, 4, '2026-12-02', '09:00:00', '18:00:00'),
        (17, 5, '2026-11-24', '09:00:00', '18:00:00'),
        (18, 5, '2026-11-25', '09:00:00', '18:00:00'),
        (19, 5, '2026-12-01', '09:00:00', '18:00:00'),
        (20, 5, '2026-12-02', '09:00:00', '18:00:00');
    SET IDENTITY_INSERT dbo.EmployeeSchedules OFF;

-- Appointments
    SET IDENTITY_INSERT dbo.Appointments ON;
    INSERT INTO dbo.Appointments
        (AppointmentID, ClientID, EmployeeID, ServiceID, StatusID, VisitDateTime,
         AgreedPrice, PlannedDurationMinute)
    VALUES
        (1, 4, 3, 9, 2, '2026-11-24T12:00:00', 300.00, 30),
        (2, 1, 1, 1, 2, '2026-11-24T10:00:00', 550.00, 60),
        (3, 1, 1, 3, 2, '2026-11-25T10:00:00', 1200.00, 90),
        (4, 1, 4, 1, 1, '2026-12-01T10:00:00', 550.00, 60),
        (5, 2, 2, 4, 2, '2026-11-24T10:00:00', 450.00, 60),
        (6, 2, 3, 7, 4, '2026-11-25T11:00:00', 800.00, 60),
        (7, 2, 3, 8, 1, '2026-12-01T10:00:00', 450.00, 30),
        (8, 2, 2, 6, 1, '2026-12-02T10:00:00', 600.00, 60),
        (9, 3, 4, 2, 2, '2026-11-24T11:00:00', 350.00, 30),
        (10, 3, 5, 5, 3, '2026-11-25T14:00:00', 650.00, 90),
        (11, 3, 1, 2, 1, '2026-12-01T11:00:00', 350.00, 30),
        (12, 4, 5, 5, 1, '2026-12-01T12:00:00', 650.00, 90),
        (13, 4, 1, 3, 1, '2026-12-02T11:00:00', 1200.00, 90),
        (14, 5, 2, 6, 2, '2026-11-24T13:00:00', 600.00, 60),
        (15, 5, 3, 10, 1, '2026-12-01T13:00:00', 350.00, 60);
    SET IDENTITY_INSERT dbo.Appointments OFF;
    -- Payments
    SET IDENTITY_INSERT dbo.Payments ON;
    INSERT INTO dbo.Payments
        (PaymentID, AppointmentID, Amount, PaymentDateTime, PaymentMethod)
    VALUES
        (1, 1, 300.00, '2026-11-24T12:30:00', N'Готівка'),
        (2, 2, 200.00, '2026-11-24T11:00:00', N'Готівка'),
        (3, 3, 1200.00, '2026-11-25T11:30:00', N'Готівка'),
        (4, 5, 450.00, '2026-11-24T11:00:00', N'Готівка'),
        (5, 9, 350.00, '2026-11-24T11:30:00', N'Готівка'),
        (6, 14, 600.00, '2026-11-24T14:00:00', N'Готівка'),
        (7, 2, 350.00, '2026-11-24T11:01:00', N'Банківська картка');
    SET IDENTITY_INSERT dbo.Payments OFF;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- 4. Збережувані процедури
CREATE PROCEDURE dbo.sp_CreateAppointment
    @ClientID INT,
    @EmployeeID INT,
    @ServiceID INT,
    @VisitDateTime DATETIME2(0)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @SpecializationID INT;
    DECLARE @Duration INT;
    DECLARE @Price DECIMAL(10,2);
    DECLARE @StatusID INT;
    DECLARE @EndDateTime DATETIME2(0);
    DECLARE @LockedEmployeeID INT;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- 1. Перевірка вхідних параметрів
        IF @ClientID IS NULL
            OR @EmployeeID IS NULL
            OR @ServiceID IS NULL
            OR @VisitDateTime IS NULL
        BEGIN
            ;THROW 50010,
                N'Необхідно заповнити всі параметри.', 1;
        END;
        -- 2. Перевірка наявності клієнта
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.Clients
            WHERE ClientID = @ClientID
)
        BEGIN
            ;THROW 50011,
                N'Клієнта не знайдено.', 1;
        END;
        -- 3. Перевірка наявності працівника
        -- та блокування його запису до завершення транзакції
        SELECT @LockedEmployeeID = EmployeeID
        FROM dbo.Employees WITH (UPDLOCK, HOLDLOCK)
        WHERE EmployeeID = @EmployeeID;
        IF @LockedEmployeeID IS NULL
        BEGIN
            ;THROW 50012,
                N'Працівника не знайдено.', 1;
        END;
        -- 4. Отримання характеристик послуги
        SELECT
            @SpecializationID = SpecializationID,
            @Duration = EstimatedDurationMinute,
            @Price = BasePrice
        FROM dbo.Services
        WHERE ServiceID = @ServiceID;
        IF @SpecializationID IS NULL
        BEGIN
            ;THROW 50013,
                N'Послугу не знайдено.', 1;
        END;
        -- 5. Перевірка спеціалізації працівника
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.EmployeeSpecializations
            WHERE EmployeeID = @EmployeeID
              AND SpecializationID = @SpecializationID
        )
        BEGIN
            ;THROW 50014,
                N'Працівник не має необхідної спеціалізації.',
                1;
        END;
        -- 6. Визначення часу завершення процедури
SET @EndDateTime =
            DATEADD(MINUTE, @Duration, @VisitDateTime);
        -- 7. Перевірка робочого графіка
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.EmployeeSchedules
            WHERE EmployeeID = @EmployeeID
              AND WorkDate = CAST(@VisitDateTime AS DATE)
              AND WorkDate = CAST(@EndDateTime AS DATE)
              AND StartTime <= CAST(@VisitDateTime AS TIME)
              AND EndTime >= CAST(@EndDateTime AS TIME)
        )
        BEGIN
            ;THROW 50015,
                N'Процедура виходить за межі робочого графіка.',
                1;
        END;
        -- 8. Перевірка накладання записів
        IF EXISTS (
            SELECT 1
            FROM dbo.Appointments AS a
            JOIN dbo.VisitStatuses AS st
                ON a.StatusID = st.StatusID
            WHERE a.EmployeeID = @EmployeeID
              AND st.StatusName IN
                  (N'Заплановано', N'Виконано')
              AND a.VisitDateTime < @EndDateTime
              AND DATEADD(
                  MINUTE,
                  a.PlannedDurationMinute,
                  a.VisitDateTime
              ) > @VisitDateTime
        )
        BEGIN
            ;THROW 50016,
                N'Працівник зайнятий у зазначений час.', 1;
        END;
        -- 9. Отримання статусу нового запису
        SELECT @StatusID = StatusID
        FROM dbo.VisitStatuses
WHERE StatusName = N'Заплановано';
        IF @StatusID IS NULL
        BEGIN
            ;THROW 50017,
                N'Не знайдено необхідного статусу.', 1;
        END;
        -- 10. Створення запису на процедуру
        INSERT INTO dbo.Appointments
            (ClientID, EmployeeID, ServiceID,
             StatusID, VisitDateTime,
             AgreedPrice, PlannedDurationMinute)
        VALUES
            (@ClientID, @EmployeeID, @ServiceID,
             @StatusID, @VisitDateTime,
             @Price, @Duration);
        COMMIT TRANSACTION;
        PRINT N'Запис на процедуру успішно створено.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

CREATE PROCEDURE dbo.sp_RegisterPayment
    @AppointmentID INT,
    @Amount DECIMAL(10,2),
    @PaymentMethod NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @AgreedPrice DECIMAL(10,2);
    DECLARE @PaidAmount DECIMAL(19,2);
    DECLARE @StatusName NVARCHAR(50);
    BEGIN TRY
        BEGIN TRANSACTION;
        -- 1. Перевірка суми оплати
IF @Amount IS NULL OR @Amount <= 0
        BEGIN
            ;THROW 50020,
                N'Сума оплати повинна бути більшою за нуль.',
                1;
        END;
        -- 2. Перевірка способу оплати
        IF @PaymentMethod IS NULL
            OR @PaymentMethod NOT IN
                (N'Готівка', N'Банківська картка')
        BEGIN
            ;THROW 50021,
                N'Недопустимий спосіб оплати.',
                1;
        END;
        -- 3. Отримання інформації про відвідування
        SELECT
            @AgreedPrice = a.AgreedPrice,
            @StatusName = st.StatusName
        FROM dbo.Appointments AS a
            WITH (UPDLOCK, HOLDLOCK)
        JOIN dbo.VisitStatuses AS st
            ON a.StatusID = st.StatusID
        WHERE a.AppointmentID = @AppointmentID;
        IF @AgreedPrice IS NULL
        BEGIN
            ;THROW 50022,
                N'Запис на процедуру не знайдено.',
                1;
        END;
        -- 4. Перевірка статусу відвідування
        IF @StatusName <> N'Виконано'
        BEGIN
            ;THROW 50023,
                N'Оплату можна зареєструвати лише за виконану процедуру.',
                1;
        END;
        -- 5. Підрахунок попередніх оплат
        SELECT @PaidAmount = ISNULL(SUM(Amount), 0)
        FROM dbo.Payments
WHERE AppointmentID = @AppointmentID;
        -- 6. Перевірка загальної суми оплат
        IF @PaidAmount + @Amount > @AgreedPrice
        BEGIN
            ;THROW 50024,
                N'Загальна сума оплат перевищує вартість процедури.',
                1;
        END;
        -- 7. Реєстрація нового платежу
        INSERT INTO dbo.Payments
            (AppointmentID, Amount,
             PaymentDateTime, PaymentMethod)
        VALUES
            (@AppointmentID, @Amount,
             SYSDATETIME(), @PaymentMethod);
        COMMIT TRANSACTION;
        PRINT N'Оплату успішно зареєстровано.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- 5. Аналітичні SQL-запити

-- 5.1. Перелік відвідувань салону
SELECT a.AppointmentID,
    c.LastName + N' ' + c.FirstName AS ClientName,
    e.LastName + N' ' + e.FirstName AS EmployeeName,
    s.ServiceName, a.VisitDateTime,
    a.PlannedDurationMinute, a.AgreedPrice, st.StatusName
FROM dbo.Appointments AS a
JOIN dbo.Clients AS c ON a.ClientID = c.ClientID
JOIN dbo.Employees AS e ON a.EmployeeID = e.EmployeeID
JOIN dbo.Services AS s ON a.ServiceID = s.ServiceID
JOIN dbo.VisitStatuses AS st ON a.StatusID = st.StatusID
ORDER BY a.VisitDateTime, a.AppointmentID;

-- 5.2. Кількість записів і виконаних процедур за послугами
SELECT s.ServiceName,
    COUNT(a.AppointmentID) AS AppointmentCount,
    SUM(CASE WHEN st.StatusName = N'Виконано'
        THEN 1 ELSE 0 END) AS CompletedCount
FROM dbo.Services AS s
LEFT JOIN dbo.Appointments AS a ON s.ServiceID = a.ServiceID
LEFT JOIN dbo.VisitStatuses AS st ON a.StatusID = st.StatusID
GROUP BY s.ServiceID, s.ServiceName
ORDER BY AppointmentCount DESC, s.ServiceName;

-- 5.3. Розподіл отриманих оплат за способами розрахунку
SELECT ISNULL(PaymentMethod, N'Разом') AS PaymentMethod,
    COUNT(*) AS PaymentCount, SUM(Amount) AS TotalAmount
FROM dbo.Payments
GROUP BY ROLLUP (PaymentMethod)
ORDER BY GROUPING(PaymentMethod), PaymentMethod;
GO
