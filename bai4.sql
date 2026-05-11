-- Chiến lược 1:
-- Ưu điểm: COde nhẹ nhàng, database tự phát sinh lỗi 
-- Nhược điểm:  Cực kì nhiều lỗ hổng, database không thể hiểu nghiệp vụ, có thể trừ âm 
-- Chiến lược 2: Đẳng cấp hơn, kiểm soát được nghiệp vụ, trả message rõ ràng, đảm bảo tính nhất quán
-- Nhược điểm: Hệ thống sẽ tốn thời gian để kiểm tra 
-- Vì thế nên chọn chiến lược 2 
USE RikkeiClinicDB;

-- Khởi tạo procedure 
DELIMITER //

CREATE PROCEDURE prc_wallet_payment (
	IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_status_message VARCHAR(100)
)

BEGIN
	-- Khởi tạo biến gán dữ liệu từ database 
	DECLARE v_balance DECIMAL(18,2);
    DECLARE v_status VARCHAR(20);
    
    START TRANSACTION;
    
    -- Gán giá trị 
    SELECT balance, status
    INTO v_balance, v_status
    FROM WALLETS
    WHERE patient_id = p_patient_id;
    
    -- Kiểm tra ví tồn tại
	IF v_balance IS NULL THEN
		ROLLBACK;
		SET p_status_message = 'Lỗi: Ví không tồn tại';
	ELSEIF p_amount <= 0 THEN
		ROLLBACK;
		SET p_status_message = 'Lỗi: Số tiền không hợp lệ';
	ELSEIF v_status <> 'Active' THEN
		ROLLBACK;
        SET p_status_message = 'Lỗi: Ví đang bị khóa';
	ELSEIF v_balance < p_amount THEN
		ROLLBACK;
        SET p_status_message = 'Lỗi: Số dư không đủ';
	ELSE
		-- Trừ tiền
        UPDATE WALLETS
        SET balance = balance - p_amount
        WHERE patient_id = p_patient_id;
        
        COMMIT;
        SET p_status_message = 'Thanh toán thành công';
	
    END IF;

END //

DELIMITER ;

CALL prc_wallet_payment(1, 200000, @msg);
SELECT @msg;

CALL prc_wallet_payment(2, 200000, @msg);
SELECT @msg;

CALL prc_wallet_payment(1, -50000, @msg);
SELECT @msg;