-- xóa thủ tục cũ nếu tồn tại
drop procedure if exists processOneClickPayment;

-- tạo thủ tục thanh toán một chạm
DELIMITER //

create procedure processOneClickPayment(
    in p_patient_id int,
    in p_amount decimal(18,2),
    out p_message varchar(255)
)
begin
    -- khai báo biến cục bộ
    declare v_balance decimal(18,2);

    -- lấy số dư hiện tại của bệnh nhân
    select balance into v_balance 
    from wallets 
    where patient_id = p_patient_id;

    -- bắt đầu giao dịch
    start transaction;

    -- mốc kiểm tra dữ liệu trước khi thực hiện
    if p_amount <= 0 then
        -- trường hợp số tiền truyền vào không hợp lệ
        set p_message = 'thất bại: số tiền thanh toán phải lớn hơn 0';
        rollback;
        
    elseif v_balance < p_amount then
        -- trường hợp không đủ tiền trong ví
        set p_message = 'thất bại: số dư ví không đủ để thanh toán';
        rollback;
        
    else
        -- thực hiện cập nhật dữ liệu khi mọi thứ hợp lệ
        -- bước 1: trừ tiền trong ví
        update wallets 
        set balance = balance - p_amount 
        where patient_id = p_patient_id;

        -- bước 2: giảm trừ công nợ tương ứng
        update patient_invoices 
        set total_due = total_due - p_amount 
        where patient_id = p_patient_id;

        -- xác nhận giao dịch thành công
        commit;
        set p_message = 'thành công: đã hoàn tất thanh toán viện phí';
    end if;

end //

DELIMITER ;