create database rikkeiclinicdb2;
use rikkeiclinicdb2;

create table appointments (
    appointment_id int primary key,
    patient_id int not null,
    doctor_id int not null,
    appointment_date datetime not null,
    a_status varchar(20) not null default 'pending'
);

insert into appointments
(appointment_id, patient_id, doctor_id, appointment_date, a_status)
values
(104, 1, 101, '2026-06-10 08:30:00', 'pending'),
(105, 2, 102, '2026-05-01 09:00:00', 'completed'),
(106, 3, 101, '2026-05-02 10:00:00', 'cancelled');

-- phần a: phân tích
-- old.status:
-- là trạng thái cũ trước khi update
-- new.status:
-- là trạng thái mới sau khi update
-- muốm kiểm tra lịch khám trước đó đã completed hay chưa
-- phải dùng old.status
-- vì old lưu dữ liệu cũ đang tồn tại trong database

delimiter //
create trigger preventstatusrevert
before update on appointments
for each row
begin
    -- logic sai:
    -- dùng new.status nên chặn cả update hợp lệ
    if new.status = 'completed' then
        signal sqlstate '45000'
        set message_text = 'loi: khong duoc phep thao tac tren lich kham nay';
    end if;
end //
delimiter ;

-- update hợp lệ:
-- chuyển pending -> completed
-- nhưng vẫn bị trigger cũ chặn
update appointments
set status = 'completed'
where appointment_id = 104;
select * from appointments;

-- phần b: sửa trigger
drop trigger if exists preventstatusrevert;
delimiter //
create trigger preventstatusrevert
before update on appointments
for each row
begin
    -- logic đúng:
    -- nếu trạng thái cũ đã completed
    -- thì không cho phép update nữa
    if old.status = 'completed' then
        signal sqlstate '45000'
        set message_text = 'loi: khong duoc phep thay doi lich kham da completed';
    end if;
end //
delimiter ;

-- test đúng:
-- pending -> completed
-- được phép
update appointments
set status = 'completed'
where appointment_id = 104;

-- test sai:
-- completed -> cancelled
-- sẽ bị chặn
update appointments
set status = 'cancelled'
where appointment_id = 105;

select * from appointments;