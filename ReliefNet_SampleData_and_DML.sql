-- PUBLIC PORTFOLIO VERSION: all people, contact details, account records, locations and vehicle identifiers
-- are synthetic examples; no actual survivor data or active login credentials are included.
/* =====================================================================
   ReliefNet - sample data and DML demo (run after ReliefNet_Schema.sql
   on an empty database, so IDENTITY values start from 1)
   ===================================================================== */
USE ReliefNet;
GO

-- Disaster events and shelter sites
INSERT dbo.DisasterEvent (EventName, DisasterType, Magnitude, EpicentreProvince, StartDate, Status) VALUES
 (N'Demo Earthquake A', 'Earthquake', 7.0, N'Demo Province A', '2023-02-06 08:00', 'Recovery'),
 (N'Demo Earthquake B', 'Earthquake', 6.5, N'Demo Province A', '2023-02-06 12:00', 'Recovery'),
 (N'Demo Flood', 'Flood', NULL, N'Demo Province B', '2026-07-10 09:00', 'Active');

INSERT dbo.ShelterSite (EventID, SiteName, SiteType, Province, District, Latitude, Longitude, OpeningDate) VALUES
 (1, N'Demo Container Site A', 'Container City', N'Demo Province A', N'Demo District A', NULL, NULL, '2023-03-01'),
 (1, N'Demo Tent Site B', 'Tent City', N'Demo Province A', N'Demo District B', NULL, NULL, '2023-02-08'),
 (2, N'Demo Tent Site C', 'Tent City', N'Demo Province A', N'Demo District C', NULL, NULL, '2023-02-09'),
 (3, N'Demo Public Shelter D', 'Public Building', N'Demo Province B', N'Demo District D', NULL, NULL, '2026-07-11');

-- Weak entity: units are numbered inside each site
INSERT dbo.ShelterUnit (SiteID, UnitNo, Block, UnitType, AreaM2, Capacity, IsAccessible, HasHeating) VALUES
 (1, 1, N'A', 'Container', 21.00, 6, 1, 1),
 (1, 2, N'A', 'Container', 21.00, 6, 0, 1),
 (1, 3, N'B', 'Container', 14.00, 4, 0, 1),
 (2, 1, N'C', 'Tent',      16.00, 4, 1, 0),
 (2, 2, N'C', 'Tent',      16.00, 4, 0, 0),
 (3, 1, N'D', 'Tent',      12.00, 3, 0, 1),
 (4, 1, N'H', 'Tent',      40.00, 10, 1, 1);

-- People (supertype) and subtypes
INSERT dbo.Person (IdentityNo, IdentityType, FirstName, LastName, BirthDate, Gender, Phone) VALUES
 ('DEMO-001', 'Foreign ID', N'Demo Person 1', N'Synthetic', '1984-01-01', 'Female', NULL), -- survivor, head
 ('DEMO-002', 'Foreign ID', N'Demo Person 2', N'Synthetic', '1982-01-01', 'Male', NULL),
 ('DEMO-003', 'Foreign ID', N'Demo Person 3', N'Synthetic', '2014-01-01', 'Female', NULL), -- child
 ('DEMO-004', 'Foreign ID', N'Demo Person 4', N'Synthetic', '1951-01-01', 'Male', NULL), -- disability scenario
 ('DEMO-005', 'Foreign ID', N'Demo Person 5', N'Synthetic', '1991-01-01', 'Male', NULL), -- survivor + volunteer
 ('DEMO-006', 'Foreign ID', N'Demo Person 6', N'Synthetic', '1994-01-01', 'Female', NULL),
 ('DEMO-007', 'Foreign ID', N'Demo Person 7', N'Synthetic', '1989-01-01', 'Male', NULL),
 ('DEMO-008', 'Foreign ID', N'Demo Person 8', N'Synthetic', '1998-01-01', 'Female', NULL);  -- 8 volunteer (logistics)

INSERT dbo.Survivor (PersonID, HealthStatus, SpecialNeeds, PriorityLevel, HouseholdHeadID, SiteID, UnitNo, CheckInDate) VALUES
 (1, N'Good',             'None',       2, NULL, 1, 1, '2023-03-02'),
 (2, N'Minor injury',     'None',       2, 1,    1, 1, '2023-03-02'),
 (3, N'Good',             'None',       1, 1,    1, 1, '2023-03-02'),
 (4, N'Uses a wheelchair','Disability', 1, NULL, 2, 1, '2023-02-10'),
 (5, N'Good',             'None',       3, NULL, 1, 2, '2023-03-05');

INSERT dbo.Volunteer (PersonID, Skill, HasDrivingLicense, AvailabilityStatus, ExperienceYears) VALUES
 (5, 'Logistics', 0, 'On Duty',   1),   -- overlapping specialization: also a survivor
 (6, 'Medical',   0, 'On Duty',   6),
 (7, 'Driver',    1, 'Available', 12),
 (8, 'Logistics', 1, 'Available', 2);

INSERT dbo.VolunteerAssignment (VolunteerID, SiteID, Role, ShiftType, StartDate, EndDate) VALUES
 (5, 1, N'Food distribution', 'Day',   '2023-03-10', NULL),
 (6, 2, N'Field nurse',       'Night', '2023-02-10', '2023-06-30'),
 (6, 1, N'Field nurse',       'Day',   '2023-07-01', NULL),
 (8, 3, N'Warehouse liaison', 'Day',   '2023-02-12', NULL);

-- Logistics
INSERT dbo.Warehouse (WarehouseName, Province, Address, StorageCapacityM3, Phone) VALUES
 (N'Demo Warehouse A', N'Demo Province A', N'Synthetic Address A', 5000, NULL),
 (N'Demo Warehouse B', N'Demo Province B', N'Synthetic Address B', 8000, NULL);

INSERT dbo.AidItem (ItemName, Category, MeasureUnit, IsPerishable, UnitVolumeM3) VALUES
 (N'Drinking water 5L', 'Water',     'piece', 1, 0.0060),
 (N'Baby formula',      'Baby Care', 'box',   1, 0.0020),
 (N'Thermal blanket',   'Shelter Material', 'piece', 0, 0.0100),
 (N'Hygiene kit',       'Hygiene',   'pack',  0, 0.0050),
 (N'Electric heater',   'Heating',   'piece', 0, 0.0400);

INSERT dbo.Donor (DonorName, DonorType, Country, Email, Phone) VALUES
 (N'Demo NGO', 'NGO', N'Türkiye', 'ngo@example.org', NULL),
 (N'Demo Company', 'Company', N'Türkiye', 'company@example.org', NULL),
 (N'Demo International Donor', 'International', N'Germany', 'international@example.org', NULL),
 (N'Demo Individual', 'Individual', N'Türkiye', 'individual@example.org', NULL);

-- Donations go through the procedure so inventory is updated in the same transaction
-- Disabled demonstration accounts. These placeholder values are NOT valid password hashes.
INSERT dbo.AppUser (Username, PasswordHash, Email, Role, PersonID, IsActive) VALUES
 ('demo_admin', 'DEMO_DISABLED', 'admin@example.org', 'Admin', NULL, 0),
 ('demo_site', 'DEMO_DISABLED', 'site@example.org', 'Site Coordinator', NULL, 0),
 ('demo_warehouse', 'DEMO_DISABLED', 'warehouse@example.org', 'Warehouse Officer', NULL, 0),
 ('demo_logistics', 'DEMO_DISABLED', 'logistics@example.org', 'Logistics Coordinator', NULL, 0);

EXEC dbo.usp_RecordDonation @DonorID = 1, @ItemID = 1, @WarehouseID = 1, @Quantity = 2000, @ExpiryDate = '2027-06-30';
EXEC dbo.usp_RecordDonation @DonorID = 2, @ItemID = 1, @WarehouseID = 1, @Quantity = 500,  @ExpiryDate = '2027-01-31';
EXEC dbo.usp_RecordDonation @DonorID = 3, @ItemID = 2, @WarehouseID = 1, @Quantity = 300,  @ExpiryDate = '2027-03-15';
EXEC dbo.usp_RecordDonation @DonorID = 1, @ItemID = 3, @WarehouseID = 1, @Quantity = 1200;
EXEC dbo.usp_RecordDonation @DonorID = 4, @ItemID = 4, @WarehouseID = 2, @Quantity = 150;
EXEC dbo.usp_RecordDonation @DonorID = 3, @ItemID = 5, @WarehouseID = 2, @Quantity = 80;

-- Aid requests (aggregation) and shipments that fulfil them
INSERT dbo.AidRequest (SiteID, ItemID, RequestedQty, Urgency) VALUES
 (1, 1, 800, 'High'),       -- 1
 (1, 2, 60,  'Critical'),   -- 2
 (2, 3, 200, 'Critical'),   -- 3
 (3, 4, 100, 'Medium');     -- 4

INSERT dbo.Shipment (WarehouseID, DriverID, VehiclePlate) VALUES
 (1, 7, 'DEMO-VEHICLE-1'),      -- 1
 (2, 8, 'DEMO-VEHICLE-2');      -- 2

INSERT dbo.ShipmentRequest (ShipmentID, RequestID, FulfilledQty) VALUES
 (1, 1, 600),
 (1, 2, 60),
 (1, 3, 200),
 (2, 4, 100);

EXEC dbo.usp_DispatchShipment @ShipmentID = 1;   -- FEFO: water from the 2027-01-31 batch first
UPDATE dbo.Shipment SET Status = 'Delivered', DeliveryDate = SYSDATETIME() WHERE ShipmentID = 1;
GO

/* =====================================================================
   DML DEMO QUERIES (for the presentation)
   ===================================================================== */

-- 1. Occupancy of every site (view + ORDER BY)
SELECT SiteName, Capacity, Occupied, OccupancyPct
FROM dbo.vSiteOccupancy ORDER BY OccupancyPct DESC;

-- 2. Accessible units that still have room for a family of 3
SELECT s.SiteName, o.Block, o.UnitNo, o.FreePlaces
FROM dbo.vUnitOccupancy o JOIN dbo.ShelterSite s ON s.SiteID = o.SiteID
WHERE o.IsAccessible = 1 AND o.Status = 'Available' AND o.FreePlaces >= 3;

-- 3. Households: head and members (self-join)
SELECT hp.FirstName + ' ' + hp.LastName AS HouseholdHead,
       mp.FirstName + ' ' + mp.LastName AS Member
FROM dbo.Survivor m
JOIN dbo.Person mp ON mp.PersonID = m.PersonID
JOIN dbo.Person hp ON hp.PersonID = m.HouseholdHeadID;

-- 4. Critical requests with no delivered shipment (NOT EXISTS)
SELECT r.RequestID, st.SiteName, a.ItemName, r.RequestedQty
FROM dbo.AidRequest r
JOIN dbo.ShelterSite st ON st.SiteID = r.SiteID
JOIN dbo.AidItem a      ON a.ItemID = r.ItemID
WHERE r.Urgency = 'Critical'
  AND NOT EXISTS (SELECT 1 FROM dbo.ShipmentRequest sr
                  JOIN dbo.Shipment sh ON sh.ShipmentID = sr.ShipmentID
                  WHERE sr.RequestID = r.RequestID AND sh.Status = 'Delivered');

-- 5. Total donations per donor type (GROUP BY ... HAVING)
SELECT d.DonorType, COUNT(*) AS Donations, SUM(dn.Quantity) AS TotalQuantity
FROM dbo.Donation dn JOIN dbo.Donor d ON d.DonorID = dn.DonorID
GROUP BY d.DonorType
HAVING SUM(dn.Quantity) > 0
ORDER BY TotalQuantity DESC;

-- 6. Stock that expires in the next 90 days
SELECT w.WarehouseName, a.ItemName, i.Quantity, i.ExpiryDate
FROM dbo.Inventory i
JOIN dbo.Warehouse w ON w.WarehouseID = i.WarehouseID
JOIN dbo.AidItem a   ON a.ItemID = i.ItemID
WHERE i.Quantity > 0 AND i.ExpiryDate <= DATEADD(day, 90, CAST(SYSDATETIME() AS date));

-- 7. Volunteers without an active assignment (NOT EXISTS)
SELECT p.FirstName, p.LastName, v.Skill
FROM dbo.Volunteer v JOIN dbo.Person p ON p.PersonID = v.PersonID
WHERE NOT EXISTS (SELECT 1 FROM dbo.VolunteerAssignment a
                  WHERE a.VolunteerID = v.PersonID AND a.EndDate IS NULL);

-- 8. UPDATE: check a survivor out (the trigger sets the unit back to Available)
UPDATE dbo.Survivor SET CheckOutDate = SYSDATETIME() WHERE PersonID = 5;

-- 9. Constraint demos (each statement is expected to fail)
-- INSERT dbo.ShelterUnit (SiteID, UnitNo, UnitType, AreaM2, Capacity) VALUES (1, 9, 'Tent', 10, 4);   -- CK_Unit_Sphere
-- UPDATE dbo.Survivor SET SiteID = 1, UnitNo = 2 WHERE PersonID = 4;                                   -- unit not accessible
-- INSERT dbo.ShipmentRequest (ShipmentID, RequestID, FulfilledQty) VALUES (2, 1, 500);                -- over-allocation

-- 10. DELETE an entity that has related rows (cascade + SET NULL)
-- DELETE FROM dbo.ShelterSite WHERE SiteID = 3;   -- removes units, assignments, requests; survivors become unassigned
-- EXEC dbo.usp_DeletePerson @PersonID = 1;        -- household members keep their records, head set to NULL
