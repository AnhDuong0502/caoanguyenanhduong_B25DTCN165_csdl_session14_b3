CREATE DATABASE rikkeiclinic_pharmacy;
USE rikkeiclinic_pharmacy;

CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    total_due DECIMAL(18,2) NOT NULL DEFAULT 0
);

CREATE TABLE medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

INSERT INTO patients VALUES
(1, 'Nguyen Van An', 0),
(2, 'Tran Thi Binh', 0);

INSERT INTO medicines VALUES
(1, 'Amoxicillin 500mg', 15000, 5),
(2, 'Panadol Extra', 5000, 20);

DELIMITER \\

CREATE PROCEDURE dispense_medicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_total DECIMAL(18,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Lỗi: Xảy ra sự cố hệ thống';
    END;

    START TRANSACTION;

    SELECT stock, price INTO v_stock, v_price
    FROM medicines
    WHERE medicine_id = p_medicine_id
    FOR UPDATE;

    IF p_quantity > v_stock THEN
        ROLLBACK;
        SET p_message = 'Lỗi: Số lượng tồn kho không đủ';
    ELSE
        SET v_total = p_quantity * v_price;

        UPDATE medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        UPDATE patients
        SET total_due = total_due + v_total
        WHERE patient_id = p_patient_id;

        COMMIT;
        SET p_message = 'Đã cấp phát thành công';
    END IF;
END\\

DELIMITER ;

CALL dispense_medicine(1, 1, 3, @msg);
SELECT @msg;
SELECT * FROM patients;
SELECT * FROM medicines;

CALL dispense_medicine(2, 1, 10, @msg);
SELECT @msg;
SELECT * FROM patients;
SELECT * FROM medicines;