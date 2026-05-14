CREATE DATABASE ss11_bt5;
USE ss11_bt5;

-- dò tìm giường trống 
DELIMITER //

CREATE PROCEDURE FindAvailableBed(
    IN p_dept_id INT,
    OUT p_bed_id INT
)
BEGIN

    SELECT bed_id
    INTO p_bed_id
    FROM Beds
    WHERE dept_id = p_dept_id
      AND status = 'Available'
    LIMIT 1

END //

DELIMITER ;

-- chuyển giường 
DELIMITER //

CREATE PROCEDURE TransferPatientBed(
    IN p_patient_id INT,
    IN p_target_dept_id INT,
    OUT p_new_bed_id INT,
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_current_bed_id INT;
    DECLARE v_patient_status VARCHAR(50);
    DECLARE v_department_name VARCHAR(100);

    -- Kiểm tra khoa tồn tại
    SELECT dept_name
    INTO v_department_name
    FROM Departments
    WHERE dept_id = p_target_dept_id;

    IF v_department_name IS NULL THEN

        SET p_new_bed_id = NULL;
        SET p_message = 'Rejected: Department not found';

    ELSE

        -- Lấy thông tin bệnh nhân
        SELECT bed_id, status
        INTO v_current_bed_id, v_patient_status
        FROM Patients
        WHERE patient_id = p_patient_id;

        -- Bẫy bệnh nhân đã xuất viện
        IF v_patient_status = 'Completed' THEN

            SET p_new_bed_id = NULL;
            SET p_message =
            'Rejected: Patient already discharged';

        ELSE

            -- Gọi procedure dò giường
            CALL FindAvailableBed(
                p_target_dept_id,
                p_new_bed_id
            );

            -- Bẫy hết giường
            IF p_new_bed_id IS NULL THEN

                SET p_message = CONCAT(
                    'Rejected: Department ',
                    v_department_name,
                    ' has no available beds'
                );

            ELSE

                -- Khóa giường mới
                UPDATE Beds
                SET status = 'Occupied'
                WHERE bed_id = p_new_bed_id;

                -- Chuyển bệnh nhân
                UPDATE Patients
                SET bed_id = p_new_bed_id
                WHERE patient_id = p_patient_id;

                -- Giải phóng giường cũ
                UPDATE Beds
                SET status = 'Available'
                WHERE bed_id = v_current_bed_id;

                SET p_message =
                'Patient transferred successfully';

            END IF;

        END IF;

    END IF;

END //

DELIMITER ;

-- chuyển khoa thành công 
CALL TransferPatientBed(
    1,
    2,
    @new_bed_id,
    @message
);

SELECT @new_bed_id, @message;


-- bẫy hết giường trống 
CALL TransferPatientBed(
    1,
    99,
    @new_bed_id,
    @message
);

SELECT @new_bed_id, @message;


-- bẫy bệnh nhân đã xuất hiện 
CALL TransferPatientBed(
    5,
    2,
    @new_bed_id,
    @message
);

SELECT @new_bed_id, @message;


-- id bệnh nhân không tồn tại 
CALL TransferPatientBed(
    1,
    9999,
    @new_bed_id,
    @message
);

SELECT @new_bed_id, @message;