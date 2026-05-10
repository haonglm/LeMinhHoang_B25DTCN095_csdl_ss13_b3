use rikkeiclinicdb;

CREATE TABLE price_changes_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(15, 2),
    new_price DECIMAL(15, 2),
    change_type VARCHAR(20),
    diff_amount DECIMAL(15, 2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //
CREATE TRIGGER trg_monitor_price_change
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    -- Chặn giá không hợp lệ 
    IF NEW.price <= 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
        
    -- Chỉ xử lý nếu giá thực sự thay đổi
    ELSEIF NEW.price <> OLD.price THEN
       
        -- Trường hợp TĂNG GIÁ
        IF NEW.price > OLD.price THEN
            INSERT INTO price_changes_log (medicine_id, old_price, new_price, change_type, diff_amount)
            VALUES (OLD.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', NEW.price - OLD.price);
        
        -- Trường hợp GIẢM GIÁ
        ELSE
            INSERT INTO price_changes_log (medicine_id, old_price, new_price, change_type, diff_amount)
            VALUES (OLD.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', OLD.price - NEW.price);
        END IF;
    END IF;
END //
DELIMITER ;


-- Tăng giá
UPDATE Medicines SET price = 20000 WHERE medicine_id = 1;

-- Giảm giá
UPDATE Medicines SET price = 18000 WHERE medicine_id = 1;

-- Cập nhật tồn kho
UPDATE Medicines SET stock = 150 WHERE medicine_id = 1;

-- Nhập giá âm
UPDATE Medicines SET price = -1000 WHERE medicine_id = 1;

-- Xem kết quả
SELECT * FROM price_changes_log;