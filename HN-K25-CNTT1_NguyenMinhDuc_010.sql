DROP DATABASE IF EXISTS cuoi_ki;
CREATE DATABASE cuoi_ki;
USE cuoi_ki;
CREATE TABLE Customers (
customer_id VARCHAR(10) PRIMARY KEY,
full_name VARCHAR(50) NOT NULL,
phone_number VARCHAR(20) NOT NULL UNIQUE,
email VARCHAR(100) NOT NULL,
join_date DATE NOT NULL DEFAULT (CURRENT_DATE)
);
CREATE TABLE Insurance_Packages(
package_id VARCHAR(10) PRIMARY KEY,
package_name VARCHAR(100) NOT NULL CHECK (package_name LIKE '%Sức khỏe%' OR package_name LIKE '%Ô tô%' OR package_name LIKE '%Nhân thọ%' OR package_name LIKE '%Du lịch%' OR package_name LIKE '%Tai nạn%'),
max_limit DECIMAL(18,2) NOT NULL CHECK(max_limit > 0),
base_premium DECIMAL(18,2) NOT NULL CHECK(base_premium > 0)
);
CREATE TABLE Policies(
policy_id VARCHAR(10) PRIMARY KEY,
customer_id VARCHAR(10) NOT NULL,
package_id VARCHAR(10) NOT NULL,
start_date DATE NOT NULL,
end_date DATE NOT NULL,
status VARCHAR(10) CHECK(status IN ('Active', 'Expired', 'Cancelled')) NOT NULL,
FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON UPDATE CASCADE ON DELETE NO ACTION,
FOREIGN KEY (package_id) REFERENCES Insurance_Packages(package_id) ON UPDATE CASCADE ON DELETE NO ACTION,
CHECK (end_date > start_date)
);
CREATE TABLE Claims (
claim_id VARCHAR(10) PRIMARY KEY,
policy_id VARCHAR(10) NOT NULL,
claim_date DATE NOT NULL DEFAULT (CURRENT_DATE),
claim_amount DECIMAL(18,2) CHECK (claim_amount > 0) NOT NULL,
status VARCHAR(10) DEFAULT 'Pending' CHECK(status IN ('Pending', 'Approved', 'Rejected')) NOT NULL,
FOREIGN KEY (policy_id) REFERENCES Policies(policy_id)
);
CREATE TABLE Claim_Processing_Log (
log_id VARCHAR(10) PRIMARY KEY,
claim_id VARCHAR(10) NOT NULL,
action_detail TEXT NOT NULL,
recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
processor VARCHAR(80) NOT NULL,
FOREIGN KEY (claim_id) REFERENCES Claims(claim_id)
);
INSERT INTO Customers(customer_id, full_name, phone_number, email, join_date)
VALUES
('C001','Nguyen Hoang Long','0901112223','long.nh@gmail.com','2024-01-15'),
('C002','Tran Thi Kim Anh','0988877766','anh.tk@yahoo.com','2024-03-10'),
('C003','Le Hoang Nam','0903334445','nam.lh@outlook.com','2025-05-20'),
('C004','Pham Minh Duc','0355556667','duc.pm@gmail.com','2025-08-12'),
('C005','Hoang Thu Thao','0779998881','thao.ht@gmail.com','2026-01-01');
INSERT INTO Insurance_Packages(package_id, package_name, max_limit ,base_premium)
VALUES
('PKG01','Bảo hiểm Sức khỏe Gold',500000000,5000000),
('PKG02','Bảo hiểm Ô tô Liberty',1000000000,15000000),
('PKG03','Bảo hiểm Nhân thọ An Bình',2000000000,25000000),
('PKG04','Bảo hiểm Du lịch Quốc tế',100000000,1000000),
('PKG05','Bảo hiểm Tai nạn 24/7',200000000,2500000);
INSERT INTO Policies(policy_id, customer_id, package_id, start_date, end_date, status)
VALUES
('POL101','C001','PKG01','2024-01-15','2025-01-15','Expired'),
('POL102','C002','PKG02','2024-03-10','2026-03-10','Active'),
('POL103','C003','PKG03','2025-05-20','2035-05-20','Active'),
('POL104','C004','PKG04','2025-08-12','2025-09-12','Expired'),
('POL105','C005','PKG01','2026-01-01','2027-01-01','Active');
INSERT INTO Claims(claim_id, policy_id, claim_date, claim_amount, status)
VALUES
('CLM901','POL102','2024-06-15',12000000,'Approved'),
('CLM902','POL103','2025-10-20',50000000,'Pending'),
('CLM903','POL101','2024-11-05',5500000,'Approved'),
('CLM904','POL105','2026-01-15',2000000,'Rejected'),
('CLM905','POL102','2025-02-10',120000000,'Approved');
INSERT INTO Claim_Processing_Log(log_id, claim_id, action_detail, recorded_at, processor)
VALUES
('L001','CLM901','Đã nhận hồ sơ hiện trường','2024-06-15 09:00','Admin_01'),
('L002','CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30','Admin_01'),
('L003','CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00','Admin_02'),
('L004','CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00','Admin_03'),
('L005','CLM905','Đã thanh toán qua chuyển khoản','2025-02-15 08:30','Accountant_01');
-- phan 2
-- 1
UPDATE Insurance_Packages
SET base_premium = base_premium * 1.15
WHERE max_limit > 500000000;
-- 2
DELETE FROM Claim_Processing_Log
WHERE recorded_at < '2025-06-20';
-- phan 3
-- 1 
SELECT * FROM Policies
WHERE status = 'Active' AND YEAR(end_date) = 2026;
-- 2
SELECT full_name, email FROM Customers
WHERE full_name LIKE '%Hoang%' AND YEAR(join_date) >= 2025;
-- 3 
SELECT * FROM Claims
ORDER BY claim_amount DESC
LIMIT 3 OFFSET 1;
-- phan 4
-- 1
SELECT c.full_name, i.package_name, p.start_date, cl.claim_amount FROM Policies p
JOIN Customers c 
ON p.customer_id = c.customer_id
JOIN Insurance_Packages i 
ON p.package_id = i.package_id
LEFT JOIN Claims cl 
ON p.policy_id = cl.policy_id;
-- 2
SELECT c.full_name, SUM(cl.claim_amount) FROM Customers c
JOIN Policies p 
ON c.customer_id = p.customer_id
JOIN Claims cl 
ON p.policy_id = cl.policy_id
WHERE cl.status = 'Approved'
GROUP BY c.customer_id, c.full_name
HAVING SUM(cl.claim_amount) > 50000000;
-- 3 
SELECT package_id, COUNT(policy_id) FROM Policies
GROUP BY package_id
HAVING COUNT(policy_id) = (SELECT MAX(reg_count)FROM (SELECT COUNT(policy_id) AS reg_count FROM Policies GROUP BY package_id) AS counts);
-- phan 5
-- 1 
CREATE INDEX idx_policy_status_date ON Policies(status, start_date);
-- 2
CREATE VIEW vw_customer_summary AS
SELECT c.full_name, COUNT(p.policy_id) AS total_policies, IFNULL(SUM(i.base_premium), 0) FROM Customers c
LEFT JOIN Policies p
ON c.customer_id = p.customer_id
LEFT JOIN Insurance_Packages i 
ON p.package_id = i.package_id
GROUP BY c.customer_id, c.full_name;
-- phan 6
-- 1 
DELIMITER //
CREATE TRIGGER trg_after_claim_approved
AFTER UPDATE ON Claims
FOR EACH ROW
BEGIN
IF NEW.status = 'Approved' AND OLD.status <> 'Approved' THEN
INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, recorded_at, processor)
VALUES (CONCAT('L', LPAD(FLOOR(RAND() * 900) + 100, 3, '0')), NEW.claim_id, 'Payment processed to customer', NOW(), 'System');
END IF;
END
//DELIMITER ;
-- 2 
DELIMITER //
CREATE TRIGGER trg_before_policy_delete
BEFORE DELETE ON Policies
FOR EACH ROW
BEGIN
IF OLD.status = 'Active' THEN
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete an Active policy';
END IF;
END
//DELIMITER ;
-- phan 7
-- 1  
DELIMITER //
CREATE PROCEDURE sp_check_claim_limit(
IN p_claim_id VARCHAR(10),
OUT p_message VARCHAR(255)
)
BEGIN
DECLARE v_claim_amount DECIMAL(18,2);
DECLARE v_max_limit DECIMAL(18,2);
SELECT cl.claim_amount, i.max_limit INTO v_claim_amount, v_max_limit
FROM Claims cl
JOIN Policies p ON cl.policy_id = p.policy_id
JOIN Insurance_Packages i ON p.package_id = i.package_id
WHERE cl.claim_id = p_claim_id;
IF v_claim_amount > v_max_limit THEN
SET p_message = 'Exceeded';
ELSE
SET p_message = 'Valid';
END IF;
END
//DELIMITER ;