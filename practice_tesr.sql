CREATE DATABASE ticket_management;
USE ticket_management;

CREATE TABLE Customers (
	customer_id VARCHAR(4) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(50) NOT NULL UNIQUE,
    register_date DATE DEFAULT (CURRENT_DATE())
);

CREATE TABLE Internet_Packages (
	package_id VARCHAR(5) PRIMARY KEY,
    package_name VARCHAR(50) NOT NULL,
    max_speed INT NOT NULL,
    monthly_fee DECIMAL(10,2) NOT NULL CHECK (monthly_fee > 0)
);

CREATE TABLE Subscriptions (
	subcription_id VARCHAR(6) PRIMARY KEY,
    customer_id VARCHAR(4) NOT NULL,
    package_id VARCHAR(5) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(10) CHECK(status IN ('Active',  'Expired', 'Cancelled')) DEFAULT 'Active',
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (package_id) REFERENCES Internet_Packages(package_id)
);

CREATE TABLE Support_Tickets (
	ticket_id VARCHAR(6) PRIMARY KEY,
    subcription_id VARCHAR(6) NOT NULL,
    created_date DATE NOT NULL,
    issue_content VARCHAR(100) NOT NULL,
    status VARCHAR(10) DEFAULT 'Pending' CHECK(status IN ('Pending', 'Resolved', 'Rejected'))
);

CREATE TABLE Ticket_Processing_Log (
	log_id VARCHAR(4) PRIMARY KEY,
    ticket_id VARCHAR(6) NOT NULL,
    action_detail VARCHAR(100) NOT NULL,
    recorded_at DATETIME DEFAULT (CURRENT_TIMESTAMP()),
    processor VARCHAR(10) NOT NULL,
    FOREIGN KEY (ticket_id) REFERENCES Support_Tickets (ticket_id)
);

INSERT INTO Customers (customer_id, full_name, phone_number, email, register_date)
VALUES
	('C001', 'Nguyen Minh Quan', '0901112233', 'quan.nm@gmail.com', '2024-01-10'),
	('C002', 'Tran Bao Chau', '0988777666', 'chau.tb@yahoo.com', '2024-04-15'),
    ('C003', 'Le Hoang Kiet', '0903334455', 'kiet.lh@gmail.com', '2025-03-20'),
    ('C004', 'Pham Gia Bao', '0355556677', 'bao.pg@outlook.com', '2025-09-01'),
    ('C005', 'Hoang Minh Thu', '0779998811', 'thu.hm@gmail.com', '2026-02-01');
    
INSERT INTO Internet_Packages (package_id, package_name, max_speed, monthly_fee)
VALUES
	('PKG01', 'Fiber Basic', 100, 250000),
    ('PKG02', 'Fiber Preminum', 300, 500000),
    ('PKG03', 'Fiber Business', 500, 1200000),
    ('PKG04', 'Gaming Ultra', 1000, 2000000),
    ('PKG05', 'Home Economy', 50, 280000);

INSERT INTO Subscriptions (subcription_id, customer_id, package_id, start_date, end_date, status)
VALUES
	('SUB101', 'C001', 'PKG01', '2024-01-10', '2025-01-10', 'Expired'),
	('SUB102', 'C002', 'PKG02', '2024-04-15', '2026-04-15', 'Active'),
	('SUB103', 'C003', 'PKG03', '2025-03-20', '2027-03-20', 'Active'),
	('SUB104', 'C004', 'PKG05', '2025-09-01', '2026-09-01', 'Active'),
	('SUB105', 'C005', 'PKG04', '2026-02-01', '2027-02-01', 'Active');

INSERT INTO Support_Tickets (ticket_id, subcription_id, created_date, issue_content, status)
VALUES
	('TIC901', 'SUB102', '2024-06-01', 'Mat ket noi internet', 'Resolved'),
	('TIC902', 'SUB103', '2025-05-10', 'Mang cham vao buoi toi', 'Pending'),
	('TIC903', 'SUB101', '2024-11-15', 'Loi modem wifi', 'Resolved'),
	('TIC904', 'SUB104', '2025-12-20', 'Khong vao duoc mang', 'Rejected'),
	('TIC905', 'SUB105', '2026-03-05', 'Yeu cau nang cap modem', 'Pending');


INSERT INTO Ticket_Processing_Log (log_id, ticket_id, action_detail, recorded_at, processor)
VALUES
	('L001', 'TIC901', 'Da kiem tra duong truyen', '2024-06-01 09:00:00', 'Staff_01'),
	('L002', 'TIC901', 'Hoan tat sua loi internet', '2024-06-01 14:00:00', 'Staff_01'),
	('L003', 'TIC902', 'Dang xu ly toc do mang', '2025-05-11 10:30:00', 'Staff_02'),
	('L004', 'TIC904', 'Tu choi ho tro do loi khach hang', '2025-12-21 15:00:00', 'Staff_03'),
	('L005', 'TIC905', 'Da tiep nhan yeu cau nang cap', '2026-03-05 16:30:00', 'Staff_04');

-- •	Viết câu lệnh tăng giá cước hàng tháng thêm 10% cho các gói có tốc độ mạng trên 300 Mbps.
UPDATE Internet_Packages
SET monthly_fee = monthly_fee * 1.1
WHERE max_speed > 300;

-- •	Viết câu lệnh xóa các nhật ký xử lý được ghi nhận trước ngày '2025-01-01'.
DELETE FROM Ticket_Processing_Log
WHERE recorded_at < '2025-01-01';

-- Liệt kê thông tin các đăng ký có trạng thái 'Active' và có ngày kết thúc trong năm 2027.
SELECT * 
FROM Subscriptions
WHERE status = 'active' AND year(end_date) = '2027';

-- Lấy thông tin khách hàng (Họ tên, Email) có tên chứa chữ 'Hoang' và đăng ký dịch vụ từ năm 2025 trở lại đây.
SELECT full_name, email
FROM Customers
WHERE full_name LIKE '%Hoang%' AND YEAR(register_date) >= '2025';

-- Sắp xếp Monthly_Fee giảm dần, bỏ qua bản ghi đầu tiên, lấy 3 bản ghi tiếp theo.
SELECT *
FROM Internet_Packages
ORDER BY monthly_fee DESC
LIMIT 3 OFFSET 1;

-- Sử dụng LEFT JOIN để hiển thị cả khách hàng chưa có yêu cầu hỗ trợ:
-- •	Tên khách hàng
-- •	Tên gói cước
-- •	Ngày bắt đầu đăng ký
-- •	Nội dung yêu cầu hỗ trợ (nếu có)

SELECT c.full_name, inter.package_name, sub.start_date, issue_content
FROM Customers c
LEFT JOIN Subscriptions sub ON sub.customer_id = c.customer_id
LEFT JOIN Internet_Packages inter ON inter.package_id = sub.package_id
LEFT JOIN Support_Tickets sup ON sup.subcription_id = sub.subcription_id;

-- Thống kê số lượng yêu cầu hỗ trợ đã xử lý thành công ('Resolved') cho từng khách hàng. Chỉ hiện những khách hàng có số lượng yêu cầu >= 1.
SELECT sub.customer_id, COUNT(sup.ticket_id) AS quantity_support
FROM Support_Tickets sup
JOIN Subscriptions sub ON sub.subcription_id = sup.subcription_id
WHERE sup.status = 'Resolved'
GROUP BY sub.customer_id
HAVING quantity_support >= 1;

CREATE INDEX idx_subscription_status_date ON Subscriptions(status, start_date);
CREATE VIEW vw_customer_package_summary AS
	SELECT c.full_name, COUNT(sub.package_id), SUM(internet.monthly_fee)
    FROM Customers c
    JOIN Subscriptions sub ON sub.customer_id = c.customer_id
    JOIN Internet_Packages internet ON internet.package_id = sub.package_id
    GROUP BY sub.customer_id; 
    
DELIMITER //
CREATE TRIGGER tg_prevent_delelte_status_active
BEFORE DELETE
ON Subscriptions
FOR EACH ROW
BEGIN
	DECLARE v_status VARCHAR(10);
    
    SELECT status INTO v_status
    FROM Subscriptions
    WHERE subcription_id = OLD.subcription_id;
    
    IF v_status = 'Active'
    THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loi: Dich vu dang hoat dong khong duoc xoa';
	END IF;
END
// DELIMITER ;

DELETE FROM Subscriptions
WHERE subcription_id = 'SUB102';


DELIMITER //
CREATE PROCEDURE sp_check_package_speed(
	IN p_package_id VARCHAR(5),
    OUT message VARCHAR(20)
)
BEGIN
	DECLARE v_max_speed INT;
    SELECT max_speed INTO v_max_speed
    FROM Internet_Packages
    WHERE package_id = p_package_id;
    
    IF v_max_speed >= 500
    THEN 
		SET message = 'High speed';
	ELSE
		SET message = 'Normal speed';
	END IF;
END
// DELIMITER 

CALL sp_check_package_speed ('PKG03', @message);
SELECT @message;




