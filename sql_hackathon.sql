
CREATE DATABASE Logistic_Management;
USE Logistic_Management;

-- PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU
CREATE TABLE Shippers (
    driver_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) UNIQUE NOT NULL,
    license_type VARCHAR(10),
    rating DECIMAL(2, 1) DEFAULT 5.0 CHECK (rating BETWEEN 0 AND 5)
);

CREATE TABLE Vehicle_Details (
    vehicle_id INT PRIMARY KEY AUTO_INCREMENT,
    driver_id INT,
    license_plate VARCHAR(20) UNIQUE NOT NULL,
    vehicle_type ENUM('Truck', 'Motorbike', 'Container'),
    max_payload DECIMAL(10, 2) CHECK (max_payload > 0),
    FOREIGN KEY (driver_id) REFERENCES Shippers(driver_id)
);

CREATE TABLE Shipments (
    shipment_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(255) NOT NULL,
    actual_weight DECIMAL(10, 2) CHECK (actual_weight > 0),
    shipment_value DECIMAL(15, 2),
    shipment_status ENUM('In Transit', 'Delivered', 'Returned')
);

CREATE TABLE Delivery_Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    shipment_id INT,
    driver_id INT,
    vehicle_id INT,
    assigned_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    shipping_fee DECIMAL(15, 2),
    order_status ENUM('Pending', 'Processing', 'Finished', 'Cancelled'),
    FOREIGN KEY (shipment_id) REFERENCES Shipments(shipment_id),
    FOREIGN KEY (driver_id) REFERENCES Shippers(driver_id),
    FOREIGN KEY (vehicle_id) REFERENCES Vehicle_Details(vehicle_id)
);


CREATE TABLE Delivery_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    current_location VARCHAR(255),
    log_time DATETIME,
    note TEXT,
    FOREIGN KEY (order_id) REFERENCES Delivery_Orders(order_id)
);

INSERT INTO Shippers (driver_id, full_name, phone_number, license_type, rating) VALUES
(1, 'Nguyen Van An', '0901234567', 'C', 4.8),
(2, 'Tran Thi Binh', '0912345678', 'A2', 5.0),
(3, 'Le Hoang Nam', '0983456789', 'FC', 4.2),
(4, 'Pham Minh Duc', '0354567890', 'B2', 4.9),
(5, 'Hoang Quoc Viet', '0775678901', 'C', 4.7);

INSERT INTO Vehicle_Details (vehicle_id, driver_id, license_plate, vehicle_type, max_payload) VALUES
(101, 1, '29C-123.45', 'Truck', 3500),
(102, 2, '59A-888.88', 'Motorbike', 500),
(103, 3, '15R-999.99', 'Container', 32000),
(104, 4, '30F-111.22', 'Truck', 1500),
(105, 5, '43C-444.55', 'Truck', 5000);

INSERT INTO Shipments (shipment_id, product_name, actual_weight, shipment_value, shipment_status) VALUES
(5001, 'Smart TV Samsung 55 inch', 25.5, 15000000, 'In Transit'),
(5002, 'Laptop Dell XPS', 2.0, 35000000, 'Delivered'),
(5003, 'Máy nén khí công nghiệp', 450.0, 120000000, 'In Transit'),
(5004, 'Thùng trái cây nhập khẩu', 115.0, 2500000, 'Returned'),
(5005, 'Máy giặt LG Inverter', 70.0, 9500000, 'In Transit');

INSERT INTO Delivery_Orders (order_id, shipment_id, driver_id, vehicle_id, assigned_time, shipping_fee, order_status) VALUES
(9001, 5001, 1, 101, '2024-05-20 08:00:00', 2000000, 'Processing'),
(9002, 5002, 2, 102, '2024-05-20 09:30:00', 3500000, 'Finished'),
(9003, 5003, 3, 103, '2024-05-20 10:15:00', 2500000, 'Processing'),
(9004, 5004, 5, 105, '2024-05-21 07:00:00', 1500000, 'Finished'),
(9005, 5005, 4, 104, '2024-05-21 08:45:00', 2500000, 'Pending');

INSERT INTO Delivery_Log (log_id, order_id, current_location, log_time, note) VALUES
(1, 9001, 'Kho tổng (Hà Nội)', '2024-05-20 08:15:00', 'Rời kho'),
(2, 9001, 'Trạm thu phí Phủ Lý', '2024-05-20 10:00:00', 'Đang giao'),
(3, 9002, 'Quận 1, TP.HCM', '2024-05-20 10:30:00', 'Đã đến điểm đích'),
(4, 9003, 'Cảng Hải Phòng', '2024-05-21 11:00:00', 'Rời kho'),
(5, 9004, 'Kho hoàn hàng (Đà Nẵng)', '2024-05-21 14:00:00', 'Đã nhập kho trả hàng');


UPDATE Delivery_Orders do
JOIN Shipments s ON do.shipment_id = s.shipment_id
SET do.shipping_fee = do.shipping_fee * 1.1
WHERE do.order_status = 'Finished' AND s.actual_weight > 100;

DELETE FROM Delivery_Log WHERE log_time < '2024-05-21';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
-- Câu 1:
SELECT license_plate, vehicle_type, max_payload 
FROM Vehicle_Details 
WHERE max_payload > 5000 OR vehicle_type = 'Container';

-- Câu 2: 
SELECT full_name, phone_number 
FROM Shippers 
WHERE (rating BETWEEN 4.5 AND 5.0) AND phone_number LIKE '090%';

-- Câu 3: 
SELECT * FROM Shipments 
ORDER BY shipment_value DESC 
LIMIT 2 OFFSET 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- Câu 1: Phương tiện tải trọng > 5000kg hoặc là Container
SELECT license_plate, vehicle_type, max_payload 
FROM Vehicle_Details 
WHERE max_payload > 5000 OR vehicle_type = 'Container';

-- Câu 2: 
SELECT full_name, phone_number 
FROM Shippers 
WHERE (rating BETWEEN 4.5 AND 5.0) AND phone_number LIKE '090%';

-- Câu 3: 
SELECT * FROM Shipments 
ORDER BY shipment_value DESC 
LIMIT 2 OFFSET 2;

-- PHẦN 4: INDEX VÀ VIEW
-- Câu 1:
CREATE INDEX idx_shipment_status_value ON Shipments(shipment_status, shipment_value);

-- Câu 2: View 
CREATE VIEW vw_driver_performance AS
SELECT 
    s.full_name, 
    COUNT(order_id) as total_orders, 
    SUM(shipping_fee) as total_revenue
FROM Shippers s
JOIN Delivery_Orders ON s.driver_id = driver_id
WHERE do.order_status <> 'Cancelled'
GROUP BY s.driver_id;
DELIMITER //

-- PHẦN 5: TRIGGER
-- Câu 1:
DELIMITER //
CREATE TRIGGER trg_after_delivery_finish
AFTER UPDATE ON Delivery_Orders
FOR EACH ROW
BEGIN
    IF NEW.order_status = 'Finished' THEN
        INSERT INTO Delivery_Log (order_id, current_location, log_time, note)
        VALUES (NEW.order_id, 'Destination Point', NOW(), 'Delivery Completed Successfully');
    END IF;
END //
DELIMITER;

DELIMITER //
-- Câu 2:
CREATE TRIGGER trg_update_driver_rating
AFTER UPDATE ON Delivery_Orders
FOR EACH ROW
BEGIN
    IF NEW.order_status = 'Finished' THEN
        UPDATE Shippers 
        SET rating = rating + 0.1
        WHERE driver_id = NEW.driver_id;
    END IF;
END //
DELIMITER ;

-- PHẦN 6: STORED PROCEDURE
-- Câu 1
DELIMITER //
CREATE PROCEDURE sp_check_payload_status(IN do_order_id int)
begin

end //
DELIMITER ;