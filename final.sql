create database HTK003;
use HTK003;

-- phàn 1
-- bảng guests
create table guests (
    guest_id int primary key,
    full_name varchar(255) not null,
    email varchar(255) not null unique,
    phone varchar(20) not null unique,
    loyalty_points int default 0 check (loyalty_points >= 0)
);

-- bảng guest_profiles
create table guest_profiles (
    profile_id int primary key,
    guest_id int,
    address varchar(255) not null,
    birthday date not null,
    national_id varchar(20) not null unique,
    foreign key (guest_id) references guests(guest_id)
);

-- bảng rooms
create table rooms (
    room_id int primary key,
    room_name varchar(100) not null,
    room_type enum('standard', 'deluxe', 'suite'),
    price_per_night decimal(15,2) not null check (price_per_night > 0),
    room_status enum('available', 'occupied', 'maintenance')
);

-- bảng bookings
create table bookings (
    booking_id int primary key,
    guest_id int,
    room_id int,
    check_in_date datetime not null,
    check_out_date datetime not null,
    total_charge decimal(15,2) not null check (total_charge > 0),
    booking_status enum('pending', 'completed', 'cancelled'),
    foreign key (guest_id) references guests(guest_id),
    foreign key (room_id) references rooms(room_id),
    constraint check_dates check (check_out_date > check_in_date)
);

-- bảng room_log
create table room_log (
    log_id int primary key auto_increment,
    room_id int,
    action_type enum('check-in', 'check-out', 'maintenance', 'cancelled'),
    change_note text not null,
    logged_at datetime default current_timestamp,
    foreign key (room_id) references rooms(room_id)
);

-- chèn dữ liệu guests
insert into guests values 
(1, 'nguyen van a', 'anv@gmail.com', '901234567', 150),
(2, 'tran thi b', 'btt@gmail.com', '912345678', 500),
(3, 'le van c', 'cle@yahoo.com', '922334455', 0),
(4, 'pham minh d', 'dpham@hotmail.com', '933445566', 1000),
(5, 'hoang anh e', 'ehoang@gmail.com', '944556677', 20);

-- chèn dữ liệu guest_profiles
insert into guest_profiles values 
(101, 1, '123 le loi, q1, hcm', '1990-05-15', '12345'),
(102, 2, '456 nguyen hue, q1, hcm', '1985-10-20', '23456'),
(103, 3, '789 phan chu trinh, da nang', '1995-12-01', '34567'),
(104, 4, '101 hoang hoa tham, ha noi', '1988-03-25', '45678'),
(105, 5, '202 tran hung dao, can tho', '2000-07-10', '56789');

-- chèn dữ liệu rooms
insert into rooms values 
(1, 'room 101', 'standard', 100000, 'available'),
(2, 'room 202', 'deluxe', 5000000, 'occupied'),
(3, 'room 303', 'suite', 300000, 'available'),
(4, 'room 104', 'standard', 200000, 'occupied'),
(5, 'room 205', 'deluxe', 2000000, 'maintenance');

-- chèn dữ liệu bookings
insert into bookings values 
(1001, 1, 1, '2023-11-15 10:30:00', '2023-11-18 12:00:00', 300000, 'completed'),
(1002, 2, 2, '2023-12-01 14:20:00', '2023-12-04 12:00:00', 20000000, 'completed'),
(1003, 1, 2, '2021-01-10 09:15:00', '2021-01-11 12:00:00', 5000000, 'pending'),
(1004, 3, 3, '2023-05-20 16:45:00', '2023-05-22 12:00:00', 900000, 'cancelled'),
(1005, 4, 4, '2024-01-18 11:00:00', '2024-01-20 12:00:00', 8000000, 'completed');

-- chèn dữ liệu room
insert into room_log (log_id, room_id, action_type, change_note, logged_at) values 
(1, 1, 'check-in', 'guest checked in', '2023-10-18 08:00:00'),
(2, 1, 'check-out', 'guest checked out', '2023-11-15 10:35:00'),
(3, 4, 'maintenance', 'room reported as damaged', '2023-11-20 15:00:00'),
(4, 2, 'check-in', 'new guest arrival', '2023-11-25 09:00:00'),
(5, 3, 'maintenance', 'schedule maintenance', '2023-12-01 13:00:00');

-- update cho khách dùng gmail
update guests set loyalty_points = loyalty_points + 200 where email like '%@gmail.com';

-- xóa room trước ngày
delete from room_log where logged_at < '2023-11-10';

-- phần 2
-- câu 1 danh sách phòng theo điều kiện
select room_name, price_per_night, room_status 
from rooms 
where price_per_night > 1000000 or room_status = 'maintenance' or room_type = 'suite';

-- câu 2 khách dùng gmail và có điểm từ 50 300
select full_name, email 
from guests 
where email like '%@gmail.com' and loyalty_points between 50 and 300;

-- câu 3 top 3 booking 
select * from bookings 
order by total_charge desc 
limit 3 offset 1;

-- phan 3
-- câu 1 liên kết thông tin đặt phòng
select g.full_name, p.national_id, b.booking_id, b.check_in_date, b.total_charge
from guests g
join guest_profiles p on g.guest_id = p.guest_id
join bookings b on g.guest_id = b.guest_id;

-- câu 2 tổng tiền theo khách
select g.full_name, sum(b.total_charge) as total_spent
from guests g
join bookings b on g.guest_id = b.guest_id
where b.booking_status = 'completed'
group by g.guest_id, g.full_name
having total_spent > 20000000;

-- câu 3 phòng giá cao nhất từng có booking thành công
select * from rooms 
where price_per_night = (
    select max(r.price_per_night) 
    from rooms r 
    join bookings b on r.room_id = b.room_id 
    where b.booking_status = 'completed'
);

-- phần 4
-- câu 1 composite index
create index idx_booking_status_cgh on bookings (booking_status, check_in_date);

-- câu 2 view thống kê khách hàng
create view vw_guest_booking_stats as
select 
    g.full_name as guest_name,
    count(b.booking_id) as total_bookings,
    sum(case when b.booking_status <> 'cancelled' then b.total_charge else 0 end) as total_paid
from guests g
left join bookings b on g.guest_id = b.guest_id
group by g.guest_id, g.full_name;

-- phan 5
-- câu 1 tự động ghi log khi hoàn thành booking
delimiter //
create trigger trg_after_update_booking_status
after update on bookings
for each row
begin
    if new.booking_status = 'completed' and old.booking_status <> 'completed' then
        insert into room_log (room_id, action_type, change_note, logged_at)
        values (new.room_id, 'check-out', 'booking completed', now());
    end if;
end //
delimiter ;

-- câu 2 cộng điểm tích lũy khi có bk mới
delimiter //
create trigger trg_update_loyalty_points
after insert on bookings
for each row
begin
    if new.booking_status = 'completed' then
        update guests 
        set loyalty_points = loyalty_points + floor(new.total_charge / 1000000) * 2
        where guest_id = new.guest_id;
    end if;
end //
delimiter ;

-- phan 6
-- cau 1
delimiter //
create procedure sp_get_room_status(in p_room_id int)
begin
    declare v_status varchar(50);
    select room_status into v_status from rooms where room_id = p_room_id;
    
    if v_status = 'available' then select 'phòng trống' as message;
    elseif v_status = 'occupied' then select 'đang có khách' as message;
    elseif v_status = 'maintenance' then select 'bảo trì' as message;
    end if;
end //
delimiter ;

