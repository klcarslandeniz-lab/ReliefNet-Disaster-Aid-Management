/* =====================================================================
   ReliefNet - Post-Disaster Shelter and Humanitarian Aid Logistics
   CMPE 232 Database Systems - Fall 2026 - Group: Aftershock
   Target: Microsoft SQL Server 2025 Developer Edition
   ===================================================================== */

-- @@ db
CREATE DATABASE ReliefNet;
GO
USE ReliefNet;
GO

/* ---------------------------------------------------------------------
   1. TABLES
   --------------------------------------------------------------------- */

-- @@ Person
CREATE TABLE dbo.Person (
    PersonID      int IDENTITY(1,1) NOT NULL,
    IdentityNo    varchar(20)   NOT NULL,
    IdentityType  varchar(20)   NOT NULL,
    FirstName     nvarchar(50)  NOT NULL,
    LastName      nvarchar(50)  NOT NULL,
    BirthDate     date          NOT NULL,
    Gender        varchar(10)   NULL,
    Phone         varchar(20)   NULL,
    CreatedAt     datetime2(0)  NOT NULL CONSTRAINT DF_Person_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt    datetime2(0)  NOT NULL CONSTRAINT DF_Person_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Person PRIMARY KEY (PersonID),
    CONSTRAINT UQ_Person_IdentityNo UNIQUE (IdentityNo),
    CONSTRAINT CK_Person_IdentityType CHECK (IdentityType IN ('TC', 'Passport', 'Foreign ID')),
    CONSTRAINT CK_Person_TCFormat CHECK (IdentityType <> 'TC'
        OR (LEN(IdentityNo) = 11 AND IdentityNo NOT LIKE '%[^0-9]%')),
    CONSTRAINT CK_Person_Gender CHECK (Gender IN ('Female', 'Male', 'Other')),
    CONSTRAINT CK_Person_BirthDate CHECK (BirthDate <= CAST(SYSDATETIME() AS date))
);
GO

-- @@ Survivor
CREATE TABLE dbo.Survivor (
    PersonID          int           NOT NULL,
    RegistrationDate  datetime2(0)  NOT NULL CONSTRAINT DF_Survivor_RegDate DEFAULT SYSDATETIME(),
    HealthStatus      nvarchar(100) NULL,
    SpecialNeeds      varchar(20)   NOT NULL CONSTRAINT DF_Survivor_SpecialNeeds DEFAULT 'None',
    PriorityLevel     tinyint       NOT NULL CONSTRAINT DF_Survivor_Priority DEFAULT 3,
    HouseholdHeadID   int           NULL,
    SiteID            int           NULL,
    UnitNo            int           NULL,
    CheckInDate       datetime2(0)  NULL,
    CheckOutDate      datetime2(0)  NULL,
    CreatedAt         datetime2(0)  NOT NULL CONSTRAINT DF_Survivor_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt        datetime2(0)  NOT NULL CONSTRAINT DF_Survivor_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Survivor PRIMARY KEY (PersonID),
    CONSTRAINT FK_Survivor_Person FOREIGN KEY (PersonID)
        REFERENCES dbo.Person(PersonID) ON DELETE CASCADE,
    CONSTRAINT FK_Survivor_HouseholdHead FOREIGN KEY (HouseholdHeadID)
        REFERENCES dbo.Survivor(PersonID),            -- NO ACTION (self reference)
    CONSTRAINT CK_Survivor_SpecialNeeds CHECK (SpecialNeeds IN
        ('None', 'Disability', 'Chronic illness', 'Pregnant', 'Infant')),
    CONSTRAINT CK_Survivor_Priority CHECK (PriorityLevel BETWEEN 1 AND 3),
    CONSTRAINT CK_Survivor_NotOwnHead CHECK (HouseholdHeadID IS NULL OR HouseholdHeadID <> PersonID),
    CONSTRAINT CK_Survivor_UnitPair CHECK ((SiteID IS NULL AND UnitNo IS NULL)
        OR (SiteID IS NOT NULL AND UnitNo IS NOT NULL)),
    CONSTRAINT CK_Survivor_Dates CHECK (CheckOutDate IS NULL
        OR (CheckInDate IS NOT NULL AND CheckOutDate >= CheckInDate))
);
GO

-- @@ Volunteer
CREATE TABLE dbo.Volunteer (
    PersonID            int          NOT NULL,
    Skill               varchar(30)  NOT NULL,
    HasDrivingLicense   bit          NOT NULL CONSTRAINT DF_Volunteer_License DEFAULT 0,
    AvailabilityStatus  varchar(20)  NOT NULL CONSTRAINT DF_Volunteer_Avail DEFAULT 'Available',
    ExperienceYears     tinyint      NOT NULL CONSTRAINT DF_Volunteer_Exp DEFAULT 0,
    CreatedAt           datetime2(0) NOT NULL CONSTRAINT DF_Volunteer_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt          datetime2(0) NOT NULL CONSTRAINT DF_Volunteer_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Volunteer PRIMARY KEY (PersonID),
    CONSTRAINT FK_Volunteer_Person FOREIGN KEY (PersonID)
        REFERENCES dbo.Person(PersonID) ON DELETE CASCADE,
    CONSTRAINT CK_Volunteer_Skill CHECK (Skill IN ('Medical', 'Logistics', 'Driver',
        'Kitchen', 'Psychosocial', 'Search & Rescue')),
    CONSTRAINT CK_Volunteer_Avail CHECK (AvailabilityStatus IN ('Available', 'On Duty', 'Unavailable')),
    CONSTRAINT CK_Volunteer_Exp CHECK (ExperienceYears <= 60)
);
GO

-- @@ DisasterEvent
CREATE TABLE dbo.DisasterEvent (
    EventID            int IDENTITY(1,1) NOT NULL,
    EventName          nvarchar(100) NOT NULL,
    DisasterType       varchar(20)   NOT NULL,
    Magnitude          decimal(3,1)  NULL,
    EpicentreProvince  nvarchar(50)  NULL,
    StartDate          datetime2(0)  NOT NULL,
    Status             varchar(20)   NOT NULL CONSTRAINT DF_Event_Status DEFAULT 'Active',
    CreatedAt          datetime2(0)  NOT NULL CONSTRAINT DF_Event_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt         datetime2(0)  NOT NULL CONSTRAINT DF_Event_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_DisasterEvent PRIMARY KEY (EventID),
    CONSTRAINT CK_Event_Type CHECK (DisasterType IN ('Earthquake', 'Flood', 'Wildfire', 'Landslide')),
    CONSTRAINT CK_Event_Magnitude CHECK (Magnitude BETWEEN 0 AND 10),
    CONSTRAINT CK_Event_Status CHECK (Status IN ('Active', 'Recovery', 'Closed'))
);
GO

-- @@ ShelterSite
CREATE TABLE dbo.ShelterSite (
    SiteID       int IDENTITY(1,1) NOT NULL,
    EventID      int            NOT NULL,
    SiteName     nvarchar(100)  NOT NULL,
    SiteType     varchar(20)    NOT NULL,
    Province     nvarchar(50)   NOT NULL,
    District     nvarchar(50)   NULL,
    Latitude     decimal(9,6)   NULL,
    Longitude    decimal(9,6)   NULL,
    OpeningDate  date           NOT NULL,
    Status       varchar(20)    NOT NULL CONSTRAINT DF_Site_Status DEFAULT 'Active',
    CreatedAt    datetime2(0)   NOT NULL CONSTRAINT DF_Site_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt   datetime2(0)   NOT NULL CONSTRAINT DF_Site_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_ShelterSite PRIMARY KEY (SiteID),
    CONSTRAINT FK_ShelterSite_Event FOREIGN KEY (EventID)
        REFERENCES dbo.DisasterEvent(EventID) ON DELETE CASCADE,
    CONSTRAINT UQ_ShelterSite_Name UNIQUE (EventID, SiteName),
    CONSTRAINT CK_Site_Type CHECK (SiteType IN ('Tent City', 'Container City', 'Public Building')),
    CONSTRAINT CK_Site_Lat CHECK (Latitude BETWEEN -90 AND 90),
    CONSTRAINT CK_Site_Lon CHECK (Longitude BETWEEN -180 AND 180),
    CONSTRAINT CK_Site_Status CHECK (Status IN ('Active', 'Full', 'Closed'))
);
GO

-- @@ ShelterUnit
CREATE TABLE dbo.ShelterUnit (
    SiteID        int           NOT NULL,
    UnitNo        int           NOT NULL,          -- partial key
    Block         nvarchar(10)  NULL,
    UnitType      varchar(20)   NOT NULL,
    AreaM2        decimal(6,2)  NOT NULL,
    Capacity      tinyint       NOT NULL,
    IsAccessible  bit           NOT NULL CONSTRAINT DF_Unit_Accessible DEFAULT 0,
    HasHeating    bit           NOT NULL CONSTRAINT DF_Unit_Heating DEFAULT 0,
    Status        varchar(20)   NOT NULL CONSTRAINT DF_Unit_Status DEFAULT 'Available',
    CreatedAt     datetime2(0)  NOT NULL CONSTRAINT DF_Unit_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt    datetime2(0)  NOT NULL CONSTRAINT DF_Unit_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_ShelterUnit PRIMARY KEY (SiteID, UnitNo),
    CONSTRAINT FK_ShelterUnit_Site FOREIGN KEY (SiteID)
        REFERENCES dbo.ShelterSite(SiteID) ON DELETE CASCADE,
    CONSTRAINT CK_Unit_UnitNo CHECK (UnitNo > 0),
    CONSTRAINT CK_Unit_Type CHECK (UnitType IN ('Tent', 'Container')),
    CONSTRAINT CK_Unit_Area CHECK (AreaM2 > 0),
    CONSTRAINT CK_Unit_Sphere CHECK (Capacity > 0 AND Capacity * 3.5 <= AreaM2),
    CONSTRAINT CK_Unit_Status CHECK (Status IN ('Available', 'Full', 'Maintenance'))
);
GO

-- Survivor -> ShelterUnit is added after ShelterUnit exists
-- @@ SurvivorUnitFK
ALTER TABLE dbo.Survivor ADD CONSTRAINT FK_Survivor_Unit
    FOREIGN KEY (SiteID, UnitNo) REFERENCES dbo.ShelterUnit(SiteID, UnitNo) ON DELETE SET NULL;
GO

-- @@ VolunteerAssignment
CREATE TABLE dbo.VolunteerAssignment (
    AssignmentID  int IDENTITY(1,1) NOT NULL,
    VolunteerID   int           NOT NULL,
    SiteID        int           NOT NULL,
    Role          nvarchar(50)  NOT NULL,
    ShiftType     varchar(10)   NOT NULL,
    StartDate     date          NOT NULL,
    EndDate       date          NULL,
    CreatedAt     datetime2(0)  NOT NULL CONSTRAINT DF_Assign_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt    datetime2(0)  NOT NULL CONSTRAINT DF_Assign_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_VolunteerAssignment PRIMARY KEY (AssignmentID),
    CONSTRAINT FK_Assign_Volunteer FOREIGN KEY (VolunteerID)
        REFERENCES dbo.Volunteer(PersonID) ON DELETE CASCADE,
    CONSTRAINT FK_Assign_Site FOREIGN KEY (SiteID)
        REFERENCES dbo.ShelterSite(SiteID) ON DELETE CASCADE,
    CONSTRAINT CK_Assign_Shift CHECK (ShiftType IN ('Day', 'Night')),
    CONSTRAINT CK_Assign_Dates CHECK (EndDate IS NULL OR EndDate >= StartDate)
);
GO

-- @@ Warehouse
CREATE TABLE dbo.Warehouse (
    WarehouseID        int IDENTITY(1,1) NOT NULL,
    WarehouseName      nvarchar(100) NOT NULL,
    Province           nvarchar(50)  NOT NULL,
    Address            nvarchar(200) NOT NULL,
    StorageCapacityM3  decimal(10,2) NOT NULL,
    Phone              varchar(20)   NULL,
    CreatedAt          datetime2(0)  NOT NULL CONSTRAINT DF_Warehouse_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt         datetime2(0)  NOT NULL CONSTRAINT DF_Warehouse_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Warehouse PRIMARY KEY (WarehouseID),
    CONSTRAINT UQ_Warehouse_Name UNIQUE (WarehouseName),
    CONSTRAINT CK_Warehouse_Capacity CHECK (StorageCapacityM3 > 0)
);
GO

-- @@ AidItem
CREATE TABLE dbo.AidItem (
    ItemID        int IDENTITY(1,1) NOT NULL,
    ItemName      nvarchar(100) NOT NULL,
    Category      varchar(20)   NOT NULL,
    MeasureUnit   varchar(10)   NOT NULL,
    IsPerishable  bit           NOT NULL CONSTRAINT DF_Item_Perishable DEFAULT 0,
    UnitVolumeM3  decimal(8,4)  NULL,
    CreatedAt     datetime2(0)  NOT NULL CONSTRAINT DF_Item_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt    datetime2(0)  NOT NULL CONSTRAINT DF_Item_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_AidItem PRIMARY KEY (ItemID),
    CONSTRAINT UQ_AidItem_Name UNIQUE (ItemName, MeasureUnit),
    CONSTRAINT CK_Item_Category CHECK (Category IN ('Food', 'Water', 'Hygiene', 'Medical',
        'Clothing', 'Baby Care', 'Heating', 'Shelter Material')),
    CONSTRAINT CK_Item_Unit CHECK (MeasureUnit IN ('box', 'litre', 'piece', 'pack', 'kg')),
    CONSTRAINT CK_Item_Volume CHECK (UnitVolumeM3 > 0)
);
GO

-- @@ Donor
CREATE TABLE dbo.Donor (
    DonorID     int IDENTITY(1,1) NOT NULL,
    DonorName   nvarchar(100) NOT NULL,
    DonorType   varchar(20)   NOT NULL,
    Country     nvarchar(50)  NOT NULL CONSTRAINT DF_Donor_Country DEFAULT N'Türkiye',
    Email       varchar(100)  NULL,
    Phone       varchar(20)   NULL,
    CreatedAt   datetime2(0)  NOT NULL CONSTRAINT DF_Donor_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt  datetime2(0)  NOT NULL CONSTRAINT DF_Donor_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Donor PRIMARY KEY (DonorID),
    CONSTRAINT CK_Donor_Type CHECK (DonorType IN ('Individual', 'NGO', 'Company',
        'Public Institution', 'International')),
    CONSTRAINT CK_Donor_Email CHECK (Email LIKE '%_@_%._%')
);
GO

-- @@ Inventory
CREATE TABLE dbo.Inventory (
    InventoryID    int IDENTITY(1,1) NOT NULL,
    WarehouseID    int           NOT NULL,
    ItemID         int           NOT NULL,
    Quantity       decimal(12,2) NOT NULL,
    ExpiryDate     date          NULL,
    LastCountDate  date          NULL,
    CreatedAt      datetime2(0)  NOT NULL CONSTRAINT DF_Inventory_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt     datetime2(0)  NOT NULL CONSTRAINT DF_Inventory_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Inventory PRIMARY KEY (InventoryID),
    CONSTRAINT FK_Inventory_Warehouse FOREIGN KEY (WarehouseID)
        REFERENCES dbo.Warehouse(WarehouseID) ON DELETE CASCADE,
    CONSTRAINT FK_Inventory_Item FOREIGN KEY (ItemID)
        REFERENCES dbo.AidItem(ItemID) ON DELETE CASCADE,
    CONSTRAINT UQ_Inventory_Batch UNIQUE (WarehouseID, ItemID, ExpiryDate),
    CONSTRAINT CK_Inventory_Qty CHECK (Quantity >= 0)
);
GO

-- @@ Donation
CREATE TABLE dbo.Donation (
    DonationID    int IDENTITY(1,1) NOT NULL,
    DonorID       int           NOT NULL,
    ItemID        int           NOT NULL,
    WarehouseID   int           NOT NULL,
    Quantity      decimal(12,2) NOT NULL,
    DonationDate  datetime2(0)  NOT NULL CONSTRAINT DF_Donation_Date DEFAULT SYSDATETIME(),
    CreatedAt     datetime2(0)  NOT NULL CONSTRAINT DF_Donation_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt    datetime2(0)  NOT NULL CONSTRAINT DF_Donation_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Donation PRIMARY KEY (DonationID),
    CONSTRAINT FK_Donation_Donor FOREIGN KEY (DonorID)
        REFERENCES dbo.Donor(DonorID) ON DELETE CASCADE,
    CONSTRAINT FK_Donation_Item FOREIGN KEY (ItemID)
        REFERENCES dbo.AidItem(ItemID) ON DELETE CASCADE,
    CONSTRAINT FK_Donation_Warehouse FOREIGN KEY (WarehouseID)
        REFERENCES dbo.Warehouse(WarehouseID) ON DELETE CASCADE,
    CONSTRAINT CK_Donation_Qty CHECK (Quantity > 0),
    CONSTRAINT CK_Donation_Date CHECK (DonationDate <= DATEADD(day, 1, SYSDATETIME()))
);
GO

-- @@ AidRequest
CREATE TABLE dbo.AidRequest (
    RequestID     int IDENTITY(1,1) NOT NULL,
    SiteID        int           NOT NULL,
    ItemID        int           NOT NULL,
    RequestedQty  decimal(12,2) NOT NULL,
    Urgency       varchar(10)   NOT NULL,
    RequestDate   datetime2(0)  NOT NULL CONSTRAINT DF_Request_Date DEFAULT SYSDATETIME(),
    Status        varchar(20)   NOT NULL CONSTRAINT DF_Request_Status DEFAULT 'Open',
    CreatedAt     datetime2(0)  NOT NULL CONSTRAINT DF_Request_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt    datetime2(0)  NOT NULL CONSTRAINT DF_Request_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_AidRequest PRIMARY KEY (RequestID),
    CONSTRAINT FK_Request_Site FOREIGN KEY (SiteID)
        REFERENCES dbo.ShelterSite(SiteID) ON DELETE CASCADE,
    CONSTRAINT FK_Request_Item FOREIGN KEY (ItemID)
        REFERENCES dbo.AidItem(ItemID) ON DELETE CASCADE,
    CONSTRAINT CK_Request_Qty CHECK (RequestedQty > 0),
    CONSTRAINT CK_Request_Urgency CHECK (Urgency IN ('Critical', 'High', 'Medium', 'Low')),
    CONSTRAINT CK_Request_Status CHECK (Status IN ('Open', 'Partially Fulfilled',
        'Fulfilled', 'Cancelled'))
);
GO

-- @@ Shipment
CREATE TABLE dbo.Shipment (
    ShipmentID    int IDENTITY(1,1) NOT NULL,
    WarehouseID   int           NOT NULL,
    DriverID      int           NULL,
    VehiclePlate  varchar(15)   NULL,
    DispatchDate  datetime2(0)  NULL,
    DeliveryDate  datetime2(0)  NULL,
    Status        varchar(20)   NOT NULL CONSTRAINT DF_Shipment_Status DEFAULT 'Planned',
    CreatedAt     datetime2(0)  NOT NULL CONSTRAINT DF_Shipment_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt    datetime2(0)  NOT NULL CONSTRAINT DF_Shipment_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Shipment PRIMARY KEY (ShipmentID),
    CONSTRAINT FK_Shipment_Warehouse FOREIGN KEY (WarehouseID)
        REFERENCES dbo.Warehouse(WarehouseID) ON DELETE CASCADE,
    CONSTRAINT FK_Shipment_Driver FOREIGN KEY (DriverID)
        REFERENCES dbo.Volunteer(PersonID) ON DELETE SET NULL,
    CONSTRAINT CK_Shipment_Status CHECK (Status IN ('Planned', 'In Transit', 'Delivered', 'Cancelled')),
    CONSTRAINT CK_Shipment_Dates CHECK (DeliveryDate IS NULL
        OR (DispatchDate IS NOT NULL AND DeliveryDate >= DispatchDate)),
    CONSTRAINT CK_Shipment_StatusDates CHECK (
        (Status = 'Planned'    AND DispatchDate IS NULL) OR
        (Status = 'In Transit' AND DispatchDate IS NOT NULL AND DeliveryDate IS NULL) OR
        (Status = 'Delivered'  AND DeliveryDate IS NOT NULL) OR
        (Status = 'Cancelled'))
);
GO

-- @@ ShipmentRequest
CREATE TABLE dbo.ShipmentRequest (
    ShipmentID    int           NOT NULL,
    RequestID     int           NOT NULL,
    FulfilledQty  decimal(12,2) NOT NULL,
    CreatedAt     datetime2(0)  NOT NULL CONSTRAINT DF_ShipReq_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt    datetime2(0)  NOT NULL CONSTRAINT DF_ShipReq_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_ShipmentRequest PRIMARY KEY (ShipmentID, RequestID),
    CONSTRAINT FK_ShipReq_Shipment FOREIGN KEY (ShipmentID)
        REFERENCES dbo.Shipment(ShipmentID) ON DELETE CASCADE,
    CONSTRAINT FK_ShipReq_Request FOREIGN KEY (RequestID)
        REFERENCES dbo.AidRequest(RequestID) ON DELETE CASCADE,
    CONSTRAINT CK_ShipReq_Qty CHECK (FulfilledQty > 0)
);
GO

-- @@ AppUser
CREATE TABLE dbo.AppUser (
    UserID        int IDENTITY(1,1) NOT NULL,
    Username      varchar(50)   NOT NULL,
    PasswordHash  varchar(256)  NOT NULL,
    Email         varchar(100)  NOT NULL,
    Role          varchar(30)   NOT NULL,
    PersonID      int           NULL,
    IsActive      bit           NOT NULL CONSTRAINT DF_AppUser_Active DEFAULT 1,
    LastLoginAt   datetime2(0)  NULL,
    CreatedAt     datetime2(0)  NOT NULL CONSTRAINT DF_AppUser_CreatedAt  DEFAULT SYSDATETIME(),
    ModifiedAt    datetime2(0)  NOT NULL CONSTRAINT DF_AppUser_ModifiedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_AppUser PRIMARY KEY (UserID),
    CONSTRAINT UQ_AppUser_Username UNIQUE (Username),
    CONSTRAINT UQ_AppUser_Email UNIQUE (Email),
    CONSTRAINT FK_AppUser_Person FOREIGN KEY (PersonID)
        REFERENCES dbo.Person(PersonID) ON DELETE SET NULL,
    CONSTRAINT CK_AppUser_Role CHECK (Role IN ('Admin', 'Site Coordinator',
        'Warehouse Officer', 'Logistics Coordinator', 'Viewer')),
    CONSTRAINT CK_AppUser_Email CHECK (Email LIKE '%_@_%._%')
);
GO

/* ---------------------------------------------------------------------
   2. INDEXES  (PRIMARY KEY and UNIQUE constraints already create indexes)
   --------------------------------------------------------------------- */
-- @@ indexes
CREATE INDEX IX_Person_Name          ON dbo.Person (LastName, FirstName);
CREATE INDEX IX_Survivor_Unit        ON dbo.Survivor (SiteID, UnitNo) INCLUDE (CheckInDate, CheckOutDate);
CREATE INDEX IX_Survivor_Household   ON dbo.Survivor (HouseholdHeadID);
CREATE INDEX IX_ShelterSite_Event    ON dbo.ShelterSite (EventID);
CREATE INDEX IX_ShelterSite_Province ON dbo.ShelterSite (Province, Status);
CREATE INDEX IX_Unit_Status          ON dbo.ShelterUnit (Status, IsAccessible) INCLUDE (Capacity);
CREATE INDEX IX_Assign_Volunteer     ON dbo.VolunteerAssignment (VolunteerID, StartDate, EndDate);
CREATE INDEX IX_Assign_Site          ON dbo.VolunteerAssignment (SiteID);
CREATE INDEX IX_Inventory_FEFO       ON dbo.Inventory (ItemID, ExpiryDate) INCLUDE (WarehouseID, Quantity);
CREATE INDEX IX_Donation_Date        ON dbo.Donation (DonationDate) INCLUDE (Quantity, DonorID);
CREATE INDEX IX_Request_Open         ON dbo.AidRequest (Status, Urgency, RequestDate);
CREATE INDEX IX_Request_Site         ON dbo.AidRequest (SiteID, ItemID);
CREATE INDEX IX_Shipment_Status      ON dbo.Shipment (Status, DispatchDate);
CREATE INDEX IX_Shipment_Driver      ON dbo.Shipment (DriverID);
CREATE INDEX IX_ShipReq_Request      ON dbo.ShipmentRequest (RequestID);
GO

/* ---------------------------------------------------------------------
   3. VIEWS
   --------------------------------------------------------------------- */
-- @@ vUnitOccupancy
CREATE VIEW dbo.vUnitOccupancy AS
SELECT u.SiteID, u.UnitNo, u.Block, u.Capacity, u.IsAccessible, u.Status,
       COUNT(s.PersonID)              AS Occupied,
       u.Capacity - COUNT(s.PersonID) AS FreePlaces
FROM dbo.ShelterUnit u
LEFT JOIN dbo.Survivor s
       ON s.SiteID = u.SiteID AND s.UnitNo = u.UnitNo
      AND s.CheckInDate IS NOT NULL AND s.CheckOutDate IS NULL
GROUP BY u.SiteID, u.UnitNo, u.Block, u.Capacity, u.IsAccessible, u.Status;
GO

-- @@ vSiteOccupancy
CREATE VIEW dbo.vSiteOccupancy AS
SELECT st.SiteID, st.SiteName, st.Province, st.Status,
       COUNT(o.UnitNo)                  AS UnitCount,
       ISNULL(SUM(o.Capacity), 0)       AS Capacity,
       ISNULL(SUM(o.Occupied), 0)       AS Occupied,
       CAST(100.0 * SUM(o.Occupied) / NULLIF(SUM(o.Capacity), 0) AS decimal(5,2)) AS OccupancyPct
FROM dbo.ShelterSite st
LEFT JOIN dbo.vUnitOccupancy o ON o.SiteID = st.SiteID
GROUP BY st.SiteID, st.SiteName, st.Province, st.Status;
GO

-- @@ vStockSummary
CREATE VIEW dbo.vStockSummary AS
SELECT a.ItemID, a.ItemName, a.Category, a.MeasureUnit,
       SUM(i.Quantity) AS TotalQuantity,
       SUM(CASE WHEN i.ExpiryDate < DATEADD(day, 7, CAST(SYSDATETIME() AS date))
                THEN i.Quantity ELSE 0 END) AS ExpiringIn7Days
FROM dbo.AidItem a
JOIN dbo.Inventory i ON i.ItemID = a.ItemID
GROUP BY a.ItemID, a.ItemName, a.Category, a.MeasureUnit;
GO

-- @@ vRequestProgress
CREATE VIEW dbo.vRequestProgress AS
SELECT r.RequestID, r.SiteID, r.ItemID, r.Urgency, r.RequestDate, r.RequestedQty, r.Status,
       ISNULL(SUM(CASE WHEN sh.Status <> 'Cancelled' THEN sr.FulfilledQty END), 0) AS AllocatedQty,
       ISNULL(SUM(CASE WHEN sh.Status = 'Delivered'  THEN sr.FulfilledQty END), 0) AS DeliveredQty
FROM dbo.AidRequest r
LEFT JOIN dbo.ShipmentRequest sr ON sr.RequestID = r.RequestID
LEFT JOIN dbo.Shipment sh        ON sh.ShipmentID = sr.ShipmentID
GROUP BY r.RequestID, r.SiteID, r.ItemID, r.Urgency, r.RequestDate, r.RequestedQty, r.Status;
GO

-- @@ vSurvivorList
CREATE VIEW dbo.vSurvivorList AS
SELECT s.PersonID,
       CASE WHEN LEN(p.IdentityNo) > 5
            THEN LEFT(p.IdentityNo, 3) + REPLICATE('X', LEN(p.IdentityNo) - 5) + RIGHT(p.IdentityNo, 2)
            ELSE REPLICATE('X', LEN(p.IdentityNo)) END AS MaskedIdentityNo,
       p.FirstName, p.LastName,
       DATEDIFF(year, p.BirthDate, SYSDATETIME())
         - CASE WHEN DATEADD(year, DATEDIFF(year, p.BirthDate, SYSDATETIME()), p.BirthDate)
                     > SYSDATETIME() THEN 1 ELSE 0 END AS Age,
       s.SpecialNeeds, s.PriorityLevel, st.SiteName, s.UnitNo, s.HouseholdHeadID
FROM dbo.Survivor s
JOIN dbo.Person p ON p.PersonID = s.PersonID
LEFT JOIN dbo.ShelterSite st ON st.SiteID = s.SiteID;
GO

/* ---------------------------------------------------------------------
   4. TRIGGERS
   --------------------------------------------------------------------- */
-- 4.1 ModifiedAt triggers (one per table)
-- @@ tr_modified_example
CREATE TRIGGER dbo.tr_Person_ModifiedAt ON dbo.Person
AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
    UPDATE t SET ModifiedAt = SYSDATETIME()
    FROM dbo.Person t JOIN inserted i ON i.PersonID = t.PersonID;
END;
GO
-- @@ tr_modified_rest
CREATE TRIGGER dbo.tr_Survivor_ModifiedAt ON dbo.Survivor AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.Survivor t JOIN inserted i ON i.PersonID = t.PersonID; END;
GO
CREATE TRIGGER dbo.tr_Volunteer_ModifiedAt ON dbo.Volunteer AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.Volunteer t JOIN inserted i ON i.PersonID = t.PersonID; END;
GO
CREATE TRIGGER dbo.tr_DisasterEvent_ModifiedAt ON dbo.DisasterEvent AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.DisasterEvent t JOIN inserted i ON i.EventID = t.EventID; END;
GO
CREATE TRIGGER dbo.tr_ShelterSite_ModifiedAt ON dbo.ShelterSite AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.ShelterSite t JOIN inserted i ON i.SiteID = t.SiteID; END;
GO
CREATE TRIGGER dbo.tr_ShelterUnit_ModifiedAt ON dbo.ShelterUnit AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.ShelterUnit t
  JOIN inserted i ON i.SiteID = t.SiteID AND i.UnitNo = t.UnitNo; END;
GO
CREATE TRIGGER dbo.tr_VolunteerAssignment_ModifiedAt ON dbo.VolunteerAssignment AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.VolunteerAssignment t JOIN inserted i ON i.AssignmentID = t.AssignmentID; END;
GO
CREATE TRIGGER dbo.tr_Warehouse_ModifiedAt ON dbo.Warehouse AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.Warehouse t JOIN inserted i ON i.WarehouseID = t.WarehouseID; END;
GO
CREATE TRIGGER dbo.tr_AidItem_ModifiedAt ON dbo.AidItem AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.AidItem t JOIN inserted i ON i.ItemID = t.ItemID; END;
GO
CREATE TRIGGER dbo.tr_Donor_ModifiedAt ON dbo.Donor AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.Donor t JOIN inserted i ON i.DonorID = t.DonorID; END;
GO
CREATE TRIGGER dbo.tr_Inventory_ModifiedAt ON dbo.Inventory AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.Inventory t JOIN inserted i ON i.InventoryID = t.InventoryID; END;
GO
CREATE TRIGGER dbo.tr_Donation_ModifiedAt ON dbo.Donation AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.Donation t JOIN inserted i ON i.DonationID = t.DonationID; END;
GO
CREATE TRIGGER dbo.tr_AidRequest_ModifiedAt ON dbo.AidRequest AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.AidRequest t JOIN inserted i ON i.RequestID = t.RequestID; END;
GO
CREATE TRIGGER dbo.tr_Shipment_ModifiedAt ON dbo.Shipment AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.Shipment t JOIN inserted i ON i.ShipmentID = t.ShipmentID; END;
GO
CREATE TRIGGER dbo.tr_ShipmentRequest_ModifiedAt ON dbo.ShipmentRequest AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.ShipmentRequest t
  JOIN inserted i ON i.ShipmentID = t.ShipmentID AND i.RequestID = t.RequestID; END;
GO
CREATE TRIGGER dbo.tr_AppUser_ModifiedAt ON dbo.AppUser AFTER UPDATE AS
BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL(@@PROCID) > 1 RETURN;
  UPDATE t SET ModifiedAt = SYSDATETIME() FROM dbo.AppUser t JOIN inserted i ON i.UserID = t.UserID; END;
GO

-- 4.2 Shelter placement rules
-- @@ tr_Survivor_Placement
CREATE TRIGGER dbo.tr_Survivor_Placement ON dbo.Survivor
AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    -- units touched by this statement only
    DECLARE @Units TABLE (SiteID int, UnitNo int, PRIMARY KEY (SiteID, UnitNo));
    INSERT @Units (SiteID, UnitNo)
        SELECT SiteID, UnitNo FROM inserted WHERE SiteID IS NOT NULL
        UNION
        SELECT SiteID, UnitNo FROM deleted  WHERE SiteID IS NOT NULL;
    IF NOT EXISTS (SELECT 1 FROM @Units) RETURN;

    IF EXISTS (SELECT 1 FROM dbo.vUnitOccupancy v
               JOIN @Units a ON a.SiteID = v.SiteID AND a.UnitNo = v.UnitNo
               WHERE v.Occupied > v.Capacity)
        THROW 50001, 'Shelter unit capacity would be exceeded.', 1;

    IF EXISTS (SELECT 1 FROM inserted i
               JOIN dbo.ShelterUnit u ON u.SiteID = i.SiteID AND u.UnitNo = i.UnitNo
               WHERE i.CheckOutDate IS NULL
                 AND (u.Status = 'Maintenance'
                      OR (i.SpecialNeeds = 'Disability' AND u.IsAccessible = 0)))
        THROW 50002, 'Selected unit is under maintenance or not accessible.', 1;

    IF EXISTS (SELECT 1 FROM inserted i
               JOIN dbo.Survivor h ON h.PersonID = i.HouseholdHeadID
               WHERE i.SiteID <> h.SiteID)
        THROW 50003, 'Household members must stay at the same shelter site as the head.', 1;

    UPDATE u
       SET Status = CASE WHEN v.FreePlaces = 0 THEN 'Full' ELSE 'Available' END
    FROM dbo.ShelterUnit u
    JOIN @Units a          ON a.SiteID = u.SiteID AND a.UnitNo = u.UnitNo
    JOIN dbo.vUnitOccupancy v ON v.SiteID = u.SiteID AND v.UnitNo = u.UnitNo
    WHERE u.Status <> 'Maintenance'
      AND u.Status <> CASE WHEN v.FreePlaces = 0 THEN 'Full' ELSE 'Available' END;
END;
GO

-- 4.3 Volunteer rules
-- @@ tr_Volunteer_Age
CREATE TRIGGER dbo.tr_Volunteer_Age ON dbo.Volunteer
AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.Person p ON p.PersonID = i.PersonID
               WHERE DATEADD(year, 18, p.BirthDate) > CAST(SYSDATETIME() AS date))
        THROW 50004, 'Volunteers must be at least 18 years old.', 1;
END;
GO
-- @@ tr_Assignment_Overlap
CREATE TRIGGER dbo.tr_Assignment_Overlap ON dbo.VolunteerAssignment
AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i
               JOIN dbo.VolunteerAssignment a
                 ON a.VolunteerID = i.VolunteerID
                AND a.AssignmentID <> i.AssignmentID
                AND a.SiteID <> i.SiteID
                AND a.StartDate <= ISNULL(i.EndDate, '9999-12-31')
                AND i.StartDate <= ISNULL(a.EndDate, '9999-12-31'))
        THROW 50005, 'Volunteer already has an overlapping assignment at another site.', 1;
END;
GO

-- 4.4 Inventory and shipment rules
-- @@ tr_Inventory_Expiry
CREATE TRIGGER dbo.tr_Inventory_Expiry ON dbo.Inventory
AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.AidItem a ON a.ItemID = i.ItemID
               WHERE a.IsPerishable = 1 AND i.ExpiryDate IS NULL)
        THROW 50006, 'Expiry date is required for perishable items.', 1;
END;
GO
-- @@ tr_Shipment_Driver
CREATE TRIGGER dbo.tr_Shipment_Driver ON dbo.Shipment
AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.Volunteer v ON v.PersonID = i.DriverID
               WHERE v.HasDrivingLicense = 0)
        THROW 50007, 'The selected driver does not have a driving license.', 1;
END;
GO

-- 4.5 Request fulfilment progress (aggregation)
-- @@ tr_ShipReq_Progress
CREATE TRIGGER dbo.tr_ShipmentRequest_Progress ON dbo.ShipmentRequest
AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Req TABLE (RequestID int PRIMARY KEY);
    INSERT @Req SELECT RequestID FROM inserted UNION SELECT RequestID FROM deleted;

    IF EXISTS (SELECT 1 FROM dbo.vRequestProgress v JOIN @Req r ON r.RequestID = v.RequestID
               WHERE v.AllocatedQty > v.RequestedQty)
        THROW 50008, 'Allocated quantity exceeds the requested quantity.', 1;

    UPDATE ar
       SET Status = CASE WHEN v.DeliveredQty >= v.RequestedQty THEN 'Fulfilled'
                         WHEN v.DeliveredQty > 0 THEN 'Partially Fulfilled'
                         ELSE 'Open' END
    FROM dbo.AidRequest ar
    JOIN @Req r               ON r.RequestID = ar.RequestID
    JOIN dbo.vRequestProgress v ON v.RequestID = ar.RequestID
    WHERE ar.Status <> 'Cancelled';
END;
GO
-- @@ tr_Shipment_Progress
CREATE TRIGGER dbo.tr_Shipment_Progress ON dbo.Shipment
AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(Status) RETURN;
    UPDATE ar
       SET Status = CASE WHEN v.DeliveredQty >= v.RequestedQty THEN 'Fulfilled'
                         WHEN v.DeliveredQty > 0 THEN 'Partially Fulfilled'
                         ELSE 'Open' END
    FROM dbo.AidRequest ar
    JOIN dbo.vRequestProgress v ON v.RequestID = ar.RequestID
    WHERE ar.Status <> 'Cancelled'
      AND ar.RequestID IN (SELECT sr.RequestID FROM dbo.ShipmentRequest sr
                           JOIN inserted i ON i.ShipmentID = sr.ShipmentID);
END;
GO

/* ---------------------------------------------------------------------
   5. STORED PROCEDURES (multi-table transactions)
   --------------------------------------------------------------------- */
-- @@ usp_RecordDonation
CREATE PROCEDURE dbo.usp_RecordDonation
    @DonorID int, @ItemID int, @WarehouseID int,
    @Quantity decimal(12,2), @ExpiryDate date = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;            -- any error rolls back the whole transaction
    BEGIN TRANSACTION;
        INSERT dbo.Donation (DonorID, ItemID, WarehouseID, Quantity)
        VALUES (@DonorID, @ItemID, @WarehouseID, @Quantity);

        UPDATE dbo.Inventory WITH (UPDLOCK, HOLDLOCK)
           SET Quantity = Quantity + @Quantity
         WHERE WarehouseID = @WarehouseID AND ItemID = @ItemID
           AND (ExpiryDate = @ExpiryDate OR (ExpiryDate IS NULL AND @ExpiryDate IS NULL));

        IF @@ROWCOUNT = 0
            INSERT dbo.Inventory (WarehouseID, ItemID, Quantity, ExpiryDate)
            VALUES (@WarehouseID, @ItemID, @Quantity, @ExpiryDate);
    COMMIT TRANSACTION;
END;
GO

-- @@ usp_DispatchShipment
CREATE PROCEDURE dbo.usp_DispatchShipment
    @ShipmentID int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
        DECLARE @WarehouseID int, @Status varchar(20), @DriverID int;
        SELECT @WarehouseID = WarehouseID, @Status = Status, @DriverID = DriverID
        FROM dbo.Shipment WITH (UPDLOCK) WHERE ShipmentID = @ShipmentID;

        IF @Status IS NULL OR @Status <> 'Planned'
            THROW 50010, 'Only a planned shipment can be dispatched.', 1;
        IF @DriverID IS NULL
            THROW 50011, 'A driver must be assigned before dispatch.', 1;

        -- quantity needed per item for this shipment
        DECLARE @Need TABLE (ItemID int PRIMARY KEY, NeedQty decimal(12,2));
        INSERT @Need
        SELECT r.ItemID, SUM(sr.FulfilledQty)
        FROM dbo.ShipmentRequest sr JOIN dbo.AidRequest r ON r.RequestID = sr.RequestID
        WHERE sr.ShipmentID = @ShipmentID
        GROUP BY r.ItemID;

        IF EXISTS (SELECT 1 FROM @Need n
                   WHERE n.NeedQty > (SELECT ISNULL(SUM(i.Quantity), 0)
                                      FROM dbo.Inventory i WITH (UPDLOCK, HOLDLOCK)
                                      WHERE i.WarehouseID = @WarehouseID AND i.ItemID = n.ItemID
                                        AND (i.ExpiryDate IS NULL
                                             OR i.ExpiryDate >= CAST(SYSDATETIME() AS date))))
            THROW 50012, 'Insufficient unexpired stock in the warehouse.', 1;

        -- FEFO: take from the batch that expires first (no expiry date = last)
        WITH Batches AS (
            SELECT i.InventoryID, i.Quantity, n.NeedQty,
                   SUM(i.Quantity) OVER (PARTITION BY i.ItemID
                        ORDER BY CASE WHEN i.ExpiryDate IS NULL THEN 1 ELSE 0 END,
                                 i.ExpiryDate, i.InventoryID
                        ROWS UNBOUNDED PRECEDING) - i.Quantity AS TakenBefore
            FROM dbo.Inventory i
            JOIN @Need n ON n.ItemID = i.ItemID
            WHERE i.WarehouseID = @WarehouseID AND i.Quantity > 0
              AND (i.ExpiryDate IS NULL OR i.ExpiryDate >= CAST(SYSDATETIME() AS date))
        )
        UPDATE inv
           SET Quantity = inv.Quantity
                 - CASE WHEN b.NeedQty - b.TakenBefore >= b.Quantity THEN b.Quantity
                        ELSE b.NeedQty - b.TakenBefore END
        FROM dbo.Inventory inv
        JOIN Batches b ON b.InventoryID = inv.InventoryID
        WHERE b.TakenBefore < b.NeedQty;

        UPDATE dbo.Shipment
           SET Status = 'In Transit', DispatchDate = SYSDATETIME()
         WHERE ShipmentID = @ShipmentID;
    COMMIT TRANSACTION;
END;
GO

-- @@ usp_DeletePerson
CREATE PROCEDURE dbo.usp_DeletePerson
    @PersonID int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
        -- household members lose their head (self-reference cannot cascade)
        UPDATE dbo.Survivor SET HouseholdHeadID = NULL WHERE HouseholdHeadID = @PersonID;
        -- cascades: Survivor, Volunteer -> VolunteerAssignment;
        -- SET NULL: Shipment.DriverID, AppUser.PersonID
        DELETE FROM dbo.Person WHERE PersonID = @PersonID;
    COMMIT TRANSACTION;
END;
GO
