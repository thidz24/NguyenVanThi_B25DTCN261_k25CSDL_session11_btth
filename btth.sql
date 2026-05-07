USE RikkeiClinicDB;


DELIMITER //

CREATE PROCEDURE ProcessPrescription(
    IN  p_patient_id    INT,
    IN  p_medicine_id   INT,
    IN  p_quantity      INT,
    IN  p_discount_code VARCHAR(50),
    OUT p_message       VARCHAR(200)
)
BEGIN
    -- Khai báo biến cục bộ
    DECLARE v_price        DECIMAL(18,2) DEFAULT 0;
    DECLARE v_stock        INT           DEFAULT 0;
    DECLARE v_total        DECIMAL(18,2) DEFAULT 0;
    DECLARE v_final_amount DECIMAL(18,2) DEFAULT 0;

    -- Đọc giá và tồn kho hiện tại vào biến cục bộ
    SELECT price, stock
    INTO   v_price, v_stock
    FROM   Medicines
    WHERE  medicine_id = p_medicine_id;

    -- Kiểm tra tồn kho
    IF v_stock < p_quantity THEN
        -- Chặn giao dịch, không chạm bảng nào
        SET p_message = 'Thất bại: Kho không đủ thuốc';

    ELSE
        -- Tính thành tiền gốc
        SET v_total = p_quantity * v_price;

        -- Áp dụng mã giảm giá (mã rác / NULL tự động tính giá gốc)
        IF p_discount_code = 'NV-RIKKEI' THEN
            SET v_final_amount = v_total * 0.5;
        ELSE
            SET v_final_amount = v_total;
        END IF;

        -- Trừ kho thuốc
        UPDATE Medicines
        SET    stock = stock - p_quantity
        WHERE  medicine_id = p_medicine_id;

        -- Cộng dồn công nợ bệnh nhân
        UPDATE Patient_Invoices
        SET    total_due    = total_due + v_final_amount,
               last_updated = NOW()
        WHERE  patient_id = p_patient_id;

        SET p_message = 'Thành công: Đã xử lý đơn thuốc';

    END IF;
END //

DELIMITER ;

CALL ProcessPrescription(1, 1, 10, NULL, @msg);
SELECT @msg AS ket_qua;
SELECT stock FROM Medicines WHERE medicine_id = 1;
SELECT total_due FROM Patient_Invoices WHERE patient_id = 1;

SELECT @msg AS ket_qua;
SELECT stock FROM Medicines WHERE medicine_id = 1;
SELECT total_due FROM Patient_Invoices WHERE patient_id = 2;

CALL ProcessPrescription(3, 2, 10, NULL, @msg);
SELECT @msg AS ket_qua;
SELECT stock FROM Medicines WHERE medicine_id = 2; 
SELECT total_due FROM Patient_Invoices WHERE patient_id = 3; 