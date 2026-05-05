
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
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);
CREATE INDEX idx_patient_vitals_time 
ON Vitals_Logs (Patient_ID, Record_Time DESC);

INSERT INTO Patients (Patient_ID, Full_Name, Admission_Time)
VALUES 
('BN001', 'Nguyễn Văn A', '2026-05-04 08:00:00'),
('BN002', 'Lê Thị B', '2026-05-04 09:30:00'),
('BN003', 'Trần Đức An', CURRENT_TIMESTAMP); 

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure, Record_Time)
VALUES 
-- Dữ liệu cho BN001 
('BN001', 75, '120/80', '2026-05-04 08:05:00'),
('BN001', 72, '118/78', '2026-05-04 08:30:00'), 

-- Dữ liệu cho BN002 
('BN002', 135, '150/100', '2026-05-04 09:35:00'),
('BN002', 145, '160/110', '2026-05-04 10:00:00'); 



CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,
    COALESCE(CAST(v.Heart_Rate AS CHAR), 'Pending') AS Heart_Rate,
    v.Blood_Pressure,
    CASE 
        WHEN v.Heart_Rate IS NULL THEN 'WAITING'
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        ELSE 'STABLE'
    END AS Urgency_Level,
    v.Record_Time
FROM Patients p
LEFT JOIN Vitals_Logs v ON p.Patient_ID = v.Patient_ID
AND v.Record_Time = (
    SELECT MAX(Record_Time) 
    FROM Vitals_Logs 
    WHERE Patient_ID = p.Patient_ID
);


UPDATE ER_Dashboard_View 
SET Heart_Rate = 80 
WHERE Patient_ID = 'BN001';