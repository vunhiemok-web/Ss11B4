
-- Dữ liệu đầu vào gồm:
-- p_patient_id: Mã bệnh nhân
-- p_phone: Số điện thoại

-- Dữ liệu đầu ra:
-- p_total_debt: Tổng công nợ của bệnh nhân

-- Loại tham số sử dụng:
-- IN  : dùng để nhận dữ liệu tra cứu
-- OUT : dùng để trả kết quả công nợ

-- Cách 1: Sử dụng cấu trúc rẽ nhánh IF...ELSEIF...ELSE

-- Ý tưởng:
-- Nếu nhập ID thì tìm theo ID
-- Nếu không có ID nhưng có Phone thì tìm theo Phone
-- Nếu cả 2 đều NULL thì báo lỗi
-- Nếu không tìm thấy dữ liệu thì trả về 0

-- Ưu điểm:
-- Dễ đọc
-- Dễ debug
-- Phù hợp cho người mới học MySQL

-- Nhược điểm:
-- Code dài hơn
-- Nhiều nhánh xử lý


-- Cách 2: Sử dụng truy vấn linh hoạt với OR

-- Ý tưởng:
--  Dùng một câu SELECT duy nhất:
--  WHERE patient_id = p_patient_id
--  OR phone = p_phone

-- Ưu điểm:
-- Code ngắn gọn
-- Ít IF hơn

-- Nhược điểm:
-- Khó kiểm soát logic hơn
-- Dễ truy xuất sai nếu cả 2 tham số NULL
-- Có thể ảnh hưởng hiệu năng nếu dữ liệu lớn

--  Tiêu chí			||	Cách 1: IF...ELSEIF	||	Cách 2: OR 
--  Dễ đọc				||	Tốt                 ||Trung bình 
--  Dễ debug			||	Tốt                 ||Khó hơn 
--  Kiểm soát NULL      ||	Tốt                 ||Khó hơn 
--  Độ ngắn gọn         || Trung bình           ||Tốt 
--  Phù hợp người mới	||	Tốt                 ||Trung bình 

-- -> Lựa chọn: Sử dụng Cách 1 (IF...ELSEIF) vì dễ kiểm soát logic và đúng yêu cầu nghiệp vụ hơn.

-- Thiết kế luồng xử lý

-- Bước 1:
-- Nhận dữ liệu đầu vào gồm ID và Phone

-- Bước 2:
-- Kiểm tra nếu cả ID và Phone đều NULL
-- -> Trả về công nợ = 0
-- -> Hiển thị thông báo lỗi

-- Bước 3:
-- Nếu có ID
-- -> Tìm công nợ theo ID

-- Bước 4:
-- Nếu không có ID nhưng có Phone
-- -> Tìm công nợ theo Phone

-- Bước 5:
-- Nếu không tìm thấy bệnh nhân
-- => Trả về công nợ = 0
-- => Hiển thị thông báo "Không tìm thấy bệnh nhân"

-- Bước 6:
-- Nếu tìm thấy dữ liệu
-- -> Trả về tổng nợ
-- -> Hiển thị thông báo thành công

DELIMITER $$

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_debt INT
)

BEGIN
    IF p_patient_id IS NULL AND p_phone IS NULL THEN

        SET p_total_debt = 0;

        SELECT 'Lỗi: Vui lòng nhập ID hoặc Số điện thoại' AS Message;

    ELSEIF p_patient_id IS NOT NULL THEN
        SELECT debt
        INTO p_total_debt
        FROM Patient
        WHERE patient_id = p_patient_id;

        IF p_total_debt IS NULL THEN

            SET p_total_debt = 0;

            SELECT 'Không tìm thấy bệnh nhân' AS Message;

        ELSE

            SELECT 'Tra cứu thành công' AS Message;

        END IF;

    ELSEIF p_phone IS NOT NULL THEN

        SELECT debt
        INTO p_total_debt
        FROM Patient
        WHERE phone = p_phone;

        IF p_total_debt IS NULL THEN

            SET p_total_debt = 0;

            SELECT 'Không tìm thấy bệnh nhân' AS Message;

        ELSE

            SELECT 'Tra cứu thành công' AS Message;

        END IF;

    END IF;

END $$

DELIMITER ;

CALL GetPatientDebt(1, NULL, @debt);
SELECT @debt;

CALL GetPatientDebt(NULL, '0901234567', @debt);
SELECT @debt;

CALL GetPatientDebt(NULL, NULL, @debt);
SELECT @debt;

CALL GetPatientDebt(9999, NULL, @debt);
SELECT @debt;


-- Procedure GetPatientDebt giúp:
-- Tra cứu công nợ linh hoạt bằng ID hoặc Phone
-- Tránh lỗi truy xuất toàn bộ dữ liệu
-- Tự động trả về thông báo trạng thái
-- Giảm tải xử lý cho Backend
-- Tăng tính an toàn và ổn định hệ thống
