CREATE DATABASE Emergency_ER;
USE Emergency_ER;

CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(20),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_patient
    FOREIGN KEY (Patient_ID)
    REFERENCES Patients(Patient_ID)
);

CREATE INDEX idx_patient_recordtime
ON Vitals_Logs(Patient_ID, Record_Time);

CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,
    p.Admission_Time,
    COALESCE(v.Heart_Rate, 'Pending') AS Heart_Rate,
    COALESCE(v.Blood_Pressure, 'Pending') AS Blood_Pressure,
    v.Record_Time,
    CASE
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        WHEN v.Heart_Rate IS NULL THEN 'Pending'
        ELSE 'STABLE'
    END AS Urgency_Level
FROM Patients p
LEFT JOIN (
    SELECT vl1.*
    FROM Vitals_Logs vl1
    INNER JOIN (
        SELECT 
            Patient_ID,
            MAX(Record_Time) AS Latest_Record
        FROM Vitals_Logs
        GROUP BY Patient_ID
    ) vl2
    ON vl1.Patient_ID = vl2.Patient_ID
    AND vl1.Record_Time = vl2.Latest_Record
) v
ON p.Patient_ID = v.Patient_ID;

INSERT INTO Patients (Patient_ID, Full_Name)
VALUES
('BN001', 'Nguyen Van A'),
('BN002', 'Tran Thi B'),
('BN003', 'Le Van C');

INSERT INTO Vitals_Logs
(Patient_ID, Heart_Rate, Blood_Pressure)
VALUES
('BN001', 80, '120/80'),
('BN001', 130, '150/95'),
('BN002', 45, '90/60');

SELECT * FROM ER_Dashboard_View;

INSERT INTO ER_Dashboard_View
VALUES
('BN999', 'Test', NOW(), 90, '120/80', NOW(), 'STABLE');

UPDATE ER_Dashboard_View
SET Heart_Rate = 100
WHERE Patient_ID = 'BN001';