-- Create Database
CREATE DATABASE IF NOT EXISTS HospitalManagementDB;
USE HospitalManagementDB;

-- Disable foreign key checks temporarily to ensure clean drop/creation sequence
SET FOREIGN_KEY_CHECKS = 0;

-- 1. Departments (Created first, altered later for circular FK)
CREATE TABLE Departments (
    DepartmentID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Location VARCHAR(150),
    HeadDoctorID INT
);

-- 2. Doctors
CREATE TABLE Doctors (
    DoctorID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    CNIC VARCHAR(15) NOT NULL UNIQUE,
    LicenseNumber VARCHAR(50) NOT NULL UNIQUE,
    Specialization VARCHAR(100),
    DepartmentID INT,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

-- Resolve structural loop: Add HeadDoctorID Foreign Key to Departments
ALTER TABLE Departments 
ADD CONSTRAINT fk_dept_head_doctor FOREIGN KEY (HeadDoctorID) REFERENCES Doctors(DoctorID);

-- 3. Nurses
CREATE TABLE Nurses (
    NurseID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    CNIC VARCHAR(15) NOT NULL UNIQUE,
    DepartmentID INT,
    ShiftType VARCHAR(50),
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

-- 4. Staff
CREATE TABLE Staff (
    StaffID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    DepartmentID INT,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

-- 5. Users
CREATE TABLE Users (
    UserID INT AUTO_INCREMENT PRIMARY KEY,
    Username VARCHAR(50) NOT NULL UNIQUE,
    PasswordHash VARCHAR(255) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    LinkedPersonID INT
);

-- 6. Patients
CREATE TABLE Patients (
    PatientID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    CNIC VARCHAR(15) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Gender VARCHAR(10) NOT NULL,
    BloodGroup VARCHAR(5),
    Phone VARCHAR(20),
    Address TEXT,
    CONSTRAINT chk_PatientGender CHECK (Gender IN ('Male', 'Female', 'Other'))
);

-- 7. Wards
CREATE TABLE Wards (
    WardID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Type VARCHAR(50),
    DepartmentID INT,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

-- 8. Beds
CREATE TABLE Beds (
    BedID INT AUTO_INCREMENT PRIMARY KEY,
    WardID INT,
    BedNumber VARCHAR(20) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Available',
    FOREIGN KEY (WardID) REFERENCES Wards(WardID) ON DELETE RESTRICT,
    CONSTRAINT chk_BedStatus CHECK (Status IN ('Available', 'Occupied', 'Maintenance'))
);

-- 9. Appointments
CREATE TABLE Appointments (
    AppointmentID INT AUTO_INCREMENT PRIMARY KEY,
    PatientID INT,
    DoctorID INT,
    DateTime DATETIME NOT NULL,
    Status VARCHAR(20) DEFAULT 'Pending',
    Reason TEXT,
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctors(DoctorID)
);

-- 10. Admissions
CREATE TABLE Admissions (
    AdmissionID INT AUTO_INCREMENT PRIMARY KEY,
    PatientID INT,
    DoctorID INT,
    BedID INT,
    AdmitDate DATETIME NOT NULL,
    DischargeDate DATETIME,
    Status VARCHAR(20) NOT NULL DEFAULT 'Active',
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctors(DoctorID),
    FOREIGN KEY (BedID) REFERENCES Beds(BedID)
);

-- 11. Prescriptions
CREATE TABLE Prescriptions (
    PrescriptionID INT AUTO_INCREMENT PRIMARY KEY,
    PatientID INT,
    DoctorID INT,
    Date DATE NOT NULL,
    Notes TEXT,
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctors(DoctorID)
);

-- 14. MedicineSuppliers
CREATE TABLE MedicineSuppliers (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    ContactPerson VARCHAR(100),
    Phone VARCHAR(20),
    Address TEXT
);

-- 13. Medicines
CREATE TABLE Medicines (
    MedicineID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Category VARCHAR(50),
    UnitPrice DECIMAL(10,2) NOT NULL,
    QuantityInStock INT NOT NULL DEFAULT 0,
    ReorderLevel INT NOT NULL DEFAULT 10,
    SupplierID INT,
    FOREIGN KEY (SupplierID) REFERENCES MedicineSuppliers(SupplierID),
    CONSTRAINT chk_MedicineStock CHECK (QuantityInStock >= 0)
);

-- 12. PrescriptionItems (Junction Table)
CREATE TABLE PrescriptionItems (
    PrescriptionItemID INT AUTO_INCREMENT PRIMARY KEY,
    PrescriptionID INT,
    MedicineID INT,
    Dosage VARCHAR(50) NOT NULL,
    Duration VARCHAR(50) NOT NULL,
    FOREIGN KEY (PrescriptionID) REFERENCES Prescriptions(PrescriptionID),
    FOREIGN KEY (MedicineID) REFERENCES Medicines(MedicineID)
);

-- 15. LabTests
CREATE TABLE LabTests (
    LabTestID INT AUTO_INCREMENT PRIMARY KEY,
    PatientID INT,
    DoctorID INT,
    TestType VARCHAR(100) NOT NULL,
    OrderDate DATETIME NOT NULL,
    Status VARCHAR(50) DEFAULT 'Ordered',
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctors(DoctorID)
);

-- 16. LabTestResults
CREATE TABLE LabTestResults (
    ResultID INT AUTO_INCREMENT PRIMARY KEY,
    LabTestID INT,
    ResultDetails TEXT NOT NULL,
    ResultDate DATETIME NOT NULL,
    TechnicianID INT,
    FOREIGN KEY (LabTestID) REFERENCES LabTests(LabTestID),
    FOREIGN KEY (TechnicianID) REFERENCES Staff(StaffID)
);

-- 17. Bills
CREATE TABLE Bills (
    BillID INT AUTO_INCREMENT PRIMARY KEY,
    PatientID INT,
    AdmissionID_AppointmentID INT NOT NULL, 
    TotalAmount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    PaidAmount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    Status VARCHAR(20) DEFAULT 'Unpaid',
    Date DATE NOT NULL,
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID),
    CONSTRAINT chk_BillTotal CHECK (TotalAmount >= 0),
    CONSTRAINT chk_BillPaid CHECK (PaidAmount >= 0)
);

-- 18. BillItems
CREATE TABLE BillItems (
    BillItemID INT AUTO_INCREMENT PRIMARY KEY,
    BillID INT,
    Description VARCHAR(255) NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    Category VARCHAR(50),
    FOREIGN KEY (BillID) REFERENCES Bills(BillID)
);

-- 19. Payments
CREATE TABLE Payments (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    BillID INT,
    Amount DECIMAL(10,2) NOT NULL,
    PaymentMethod VARCHAR(50) NOT NULL,
    PaymentDate DATETIME NOT NULL,
    FOREIGN KEY (BillID) REFERENCES Bills(BillID)
);

-- 20. InsuranceProviders
CREATE TABLE InsuranceProviders (
    InsuranceID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    ContactInfo VARCHAR(255)
);

-- 21. PatientInsurance (Junction Table)
CREATE TABLE PatientInsurance (
    PatientInsuranceID INT AUTO_INCREMENT PRIMARY KEY,
    PatientID INT,
    InsuranceID INT,
    PolicyNumber VARCHAR(50) NOT NULL,
    CoveragePercent DECIMAL(5,2) NOT NULL,
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID),
    FOREIGN KEY (InsuranceID) REFERENCES InsuranceProviders(InsuranceID)
);

-- 22. AuditLogs
CREATE TABLE AuditLogs (
    LogID INT AUTO_INCREMENT PRIMARY KEY,
    UserID INT,
    Action VARCHAR(100) NOT NULL,
    Module VARCHAR(100) NOT NULL,
    Timestamp DATETIME NOT NULL,
    Details TEXT,
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

SET FOREIGN_KEY_CHECKS = 1;

USE HospitalManagementDB;

-- 1. Departments (Temporary NULL value for HeadDoctorID due to sequential row initialization dependencies)
INSERT INTO Departments (Name, Location, HeadDoctorID) VALUES 
('Cardiology', 'Building A, 2nd Floor', NULL),
('Pediatrics', 'Building B, 1st Floor', NULL),
('General Medicine', 'Building A, 1st Floor', NULL);

-- 2. Doctors
INSERT INTO Doctors (Name, CNIC, LicenseNumber, Specialization, DepartmentID) VALUES 
('Dr. Ahmed Khan', '42101-1234567-1', 'LIC-99882', 'Cardiologist', 1),
('Dr. Sara Malik', '42101-7654321-2', 'LIC-11223', 'Pediatrician', 2),
('Dr. John Doe', '42101-5555555-3', 'LIC-44556', 'General Physician', 3);

-- Safe Update: Tie Doctors to Department Head Fields now that keys are registered
UPDATE Departments SET HeadDoctorID = 1 WHERE DepartmentID = 1;
UPDATE Departments SET HeadDoctorID = 2 WHERE DepartmentID = 2;
UPDATE Departments SET HeadDoctorID = 3 WHERE DepartmentID = 3;

-- 3. Nurses
INSERT INTO Nurses (Name, CNIC, DepartmentID, ShiftType) VALUES 
('Nurse Maryam', '42101-1111111-1', 1, 'Night'),
('Nurse Ayesha', '42101-2222222-2', 2, 'Day');

-- 4. Staff
INSERT INTO Staff (Name, Role, DepartmentID) VALUES 
('Zane Smith', 'Lab Technician', 3),
('Emily Watson', 'Receptionist', 3);

-- 5. Users
INSERT INTO Users (Username, PasswordHash, Role, LinkedPersonID) VALUES 
('ahmed.cardio', 'hash_secure_pass_1', 'Doctor', 1),
('zane.lab', 'hash_secure_pass_2', 'Staff', 1);

-- 6. Patients
INSERT INTO Patients (Name, CNIC, DateOfBirth, Gender, BloodGroup, Phone, Address) VALUES 
('Ali Raza', '42101-9999999-9', '1988-06-15', 'Male', 'A+', '+923001234567', '123 Main St, Karachi'),
('Sana Fatima', '42101-8888888-8', '2015-04-20', 'Female', 'O-', '+923119876543', '45-B Phase 2, Lahore');

-- 7. Wards
INSERT INTO Wards (Name, Type, DepartmentID) VALUES 
('ICU Card', 'Intensive Care', 1),
('General Ped', 'General', 2);

-- 8. Beds
INSERT INTO Beds (WardID, BedNumber, Status) VALUES 
(1, 'ICU-01', 'Available'),
(1, 'ICU-02', 'Occupied'),
(2, 'PED-101', 'Available');

-- 9. Appointments
INSERT INTO Appointments (PatientID, DoctorID, DateTime, Status, Reason) VALUES 
(1, 1, '2026-06-27 10:00:00', 'Pending', 'Routine cardiac checkup'),
(2, 2, '2026-06-28 11:30:00', 'Confirmed', 'Seasonal fever checkup');

-- 10. Admissions
INSERT INTO Admissions (PatientID, DoctorID, BedID, AdmitDate, DischargeDate, Status) VALUES 
(1, 1, 2, '2026-06-25 08:00:00', NULL, 'Active');

-- 11. Prescriptions
INSERT INTO Prescriptions (PatientID, DoctorID, Date, Notes) VALUES 
(1, 1, '2026-06-25', 'Take medications strictly after meals.');

-- 14. MedicineSuppliers
INSERT INTO MedicineSuppliers (Name, ContactPerson, Phone, Address) VALUES 
('PharmaCorp', 'Mr. Bilal', '021-33445566', 'Industrial Area, Karachi');

-- 13. Medicines
INSERT INTO Medicines (Name, Category, UnitPrice, QuantityInStock, ReorderLevel, SupplierID) VALUES 
('Aspirin', 'Analgesic', 5.50, 500, 50, 1),
('Paracetamol Syrup', 'Antipyretic', 45.00, 12, 15, 1);

-- 12. PrescriptionItems
INSERT INTO PrescriptionItems (PrescriptionID, MedicineID, Dosage, Duration) VALUES 
(1, 1, '75mg once daily', '1 Month');

-- 15. LabTests
INSERT INTO LabTests (PatientID, DoctorID, TestType, OrderDate, Status) VALUES 
(1, 1, 'ECG', '2026-06-25 09:00:00', 'Completed');

-- 16. LabTestResults
INSERT INTO LabTestResults (LabTestID, ResultDetails, ResultDate, TechnicianID) VALUES 
(1, 'Sinus rhythm normal, mild ST elevation noted.', '2026-06-25 10:30:00', 1);

-- 17. Bills
INSERT INTO Bills (PatientID, AdmissionID_AppointmentID, TotalAmount, PaidAmount, Status, Date) VALUES 
(1, 1, 1500.00, 500.00, 'Partial', '2026-06-25');

-- 18. BillItems
INSERT INTO BillItems (BillID, Description, Amount, Category) VALUES 
(1, 'ICU Ward Room Rent - 1 Day', 1000.00, 'Room Charges'),
(1, 'ECG Lab Test Fee', 500.00, 'Lab Charges');

-- 19. Payments
INSERT INTO Payments (BillID, Amount, PaymentMethod, PaymentDate) VALUES 
(1, 500.00, 'Cash', '2026-06-25 11:00:00');

-- 20. InsuranceProviders
INSERT INTO InsuranceProviders (Name, ContactInfo) VALUES 
('EFU Life Insurance', 'info@efulife.com');

-- 21. PatientInsurance
INSERT INTO PatientInsurance (PatientID, InsuranceID, PolicyNumber, CoveragePercent) VALUES 
(1, 1, 'POL-776655', 80.00);

-- 22. AuditLogs
INSERT INTO AuditLogs (UserID, Action, Module, Timestamp, Details) VALUES 
(2, 'INSERT', 'Admissions', '2026-06-25 08:05:00', 'Admitted patient Ali Raza to Bed ICU-02');
