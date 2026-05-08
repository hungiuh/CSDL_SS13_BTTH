USE RikkeiClinicDB;

/*
	- Trigger nên dùng sự kiện BEFORE INSERT trên bảng Service_Usages vì hệ thống cần 
    kiểm tra ví và tính tiền trước khi dữ liệu được lưu vào database. 
    - Nếu ví bị khóa hoặc không đủ tiền thì có thể chặn giao dịch ngay lập tức.
    - Các biến cần dùng
		+ v_service_price: lưu giá dịch vụ lấy từ bảng Services
        + v_wallet_balance: lưu số dư ví của bệnh nhân
        + v_wallet_status: lưu trạng thái ví 
*/

DELIMITER //
CREATE TRIGGER AutoDeductWallet
BEFORE INSERT ON Service_Usages
FOR EACH ROW
BEGIN
    DECLARE v_service_price DECIMAL(18,2);
    DECLARE v_wallet_balance DECIMAL(18,2);
    DECLARE v_wallet_status VARCHAR(20);

    SELECT price
    INTO v_service_price
    FROM Services
    WHERE service_id = NEW.service_id;

    SET NEW.actual_price = v_service_price;

    SELECT balance, status
    INTO v_wallet_balance, v_wallet_status
    FROM Wallets
    WHERE patient_id = NEW.patient_id;

    IF v_wallet_status = 'Inactive' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'That bai: Vi tra truoc dang bi khoa';
    END IF;

    IF v_wallet_balance < v_service_price THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'That bai: So du vi khong du de thanh toan';
    END IF;

    UPDATE Wallets
    SET balance = balance - v_service_price
    WHERE patient_id = NEW.patient_id;
END //
DELIMITER ;

INSERT INTO Service_Usages(patient_id, service_id)
VALUES (1, 1);

SELECT * 
FROM Wallets
WHERE patient_id = 1;

INSERT INTO Service_Usages(patient_id, service_id)
VALUES (3, 1);

INSERT INTO Service_Usages(patient_id, service_id)
VALUES (2, 1);