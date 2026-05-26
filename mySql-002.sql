DROP DATABASE IF EXISTS test;
CREATE DATABASE test;
USE test;

-- Khách hàng
create table Customers (
	Customer_ID varchar(4) primary key unique,
    Full_name varchar(255) not null,
    Phone_Number varchar(10) not null unique,
	Email  varchar(255) not null unique,
    Join_Date date
);

-- Gói bảo hiểm
create table Insurance_Packages (
	Packed_ID varchar(5) primary key unique,
    Packed_Name varchar(255) not null unique,
    Max_Limit int check(Max_Limit > 0), -- Hạn mức chi trả
    Base_Premium int check(Base_Premium > 0) -- Phí bảo hiểm
);

-- Hợp đồng bảo hiểm
create table Policies (
	Policy_ID varchar(6) primary key unique,
    Customer_ID varchar(4),
    Packed_ID varchar(5),
	Start_date date,
    End_date date,
    Status enum('Active', 'Expired', 'Cancelled') default 'Active',
    foreign key (Customer_ID) references Customers(Customer_ID),
    foreign key (Packed_ID) references Insurance_Packages(Packed_ID)
);

-- Yêu cầu bồi thường
create table Claims (
	Claims_ID varchar(6) primary key unique,
	Policy_ID varchar(6),
	Claim_Date date,
    Claim_amount int check(Claim_amount > 0), -- số tiền yêu cầu bồi thường
	Status enum('Pending', 'Approved', 'Rejected') default 'Pending',
    foreign key (Policy_ID) references Policies(Policy_ID)
);

-- Lịch sử yêu cầu bồi thường
create table Claim_Processing_Log ( 
	Log_ID int primary key auto_increment unique,
	Claims_ID varchar(6),
    Action_Detail varchar(255) not null,
    Record_at datetime,
    Processor varchar(255) not null,
    foreign key (Claims_ID) references Claims(Claims_ID)
);

insert into customers(Customer_ID, Full_name, Phone_Number, Email, Join_Date) values
('C001', 'Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
('C002', 'Tran Thi Kim Anh', '0988877766', 'anh.tk@yahoo.com', '2024-03-10'),
('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
('C005', 'Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2025-12-20');

insert into insurance_packages(Packed_ID, Packed_Name, Max_Limit, Base_Premium) values
('PKG01', 'Bảo hiểm sức khỏe Gold', 500000000, 5000000),
('PKG02', 'Bảo hiểm ô tô Liberty', 1000000000, 15000000),
('PKG03', 'Bảo hiểm nhân thọ An Bình', 2000000000, 250000000),
('PKG04', 'Bảo hiểm du lịch quốc tế', 100000000, 1000000),
('PKG05', 'Bảo hiểm tai nạn 24/7', 200000000, 2500000);

insert into policies(Policy_ID, Customer_ID, Packed_ID, Start_date, End_date, Status) values
('POL101', 'C001', 'PKG01', '2024-01-15', '2025-01-15', 'Expired'),
('POL102', 'C002', 'PKG02', '2024-03-10', '2027-03-10', 'Active'),
('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'), -- !
('POL104', 'C004', 'PKG04', '2025-08-12', '2025-09-12', 'Expired'),
('POL105', 'C005', 'PKG01', '2024-01-01', '2027-01-01', 'Active');

insert into claims(Claims_ID, Policy_ID, Claim_Date, Claim_amount, Status) values
('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
('CLM903', 'POL101', '2024-11-05', 5500000, 'Approved'),
('CLM904', 'POL105', '2026-01-15', 2000000, 'Approved'),
('CLM905', 'POL102', '2025-02-10', 12000000, 'Rejected'),
('CLM906', 'POL105', '2026-06-01', 60000000, 'Pending');

insert into claim_processing_log(Claims_ID, Action_Detail, Record_at, Processor) values
('CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00:00', 'Admin_01'),
('CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30:00', 'Admin_01'),
('CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00:00', 'Admin_02'),
('CLM903', 'Payment processed to customer', '2024-11-06 10:00:00', 'SYSTEM'),
('CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2026-01-16 16:00:00', 'Admin_03'),
('CLM905', 'Đã thanh toán qua chuyển khoản', '2025-02-15 08:30:00', 'Accountant_01');


-- Câu 2
update insurance_packages set Base_Premium = Base_Premium + 15
where Max_Limit > 500000000;
select Packed_ID, Max_Limit, Base_Premium from insurance_packages;

-- Câu 3
DELETE FROM claim_processing_log WHERE Action_Detail < '2025-06-17';
select Claims_ID, Action_Detail, Record_at, Processor from claim_processing_log;

-- Phần 3
-- Câu 1
select Policy_ID, Customer_ID, End_date, Status from policies
where Status LIKE 'Active' and (End_date between '2027-01-01' and '2027-12-31');

-- Câu 2
select Full_name, Email from customers
where Full_name LIKE '%Hoang%'
and Join_Date > '2025-01-01';

-- Câu 3
select Claims_ID, Policy_ID, Claim_amount from claims
order by Claim_amount desc
limit 3 offset 1;

-- Phần 4
-- Câu 1
select cus.Full_name, 
		ip.Packed_Name, 
        p.Start_date,
        cl.Claim_amount
from policies p
left join customers cus on cus.Customer_ID = p.Customer_ID
left join insurance_packages ip on ip.Packed_ID = p.Packed_ID
left join claims cl on cl.Policy_ID = p.Policy_ID;

-- Câu 2
-- select cu.Customer_ID,
-- 		cu.Full_name,
--         sum(cl.Claim_amount) as total_claim
-- from customers cu 
-- left join claims cl on cl.Claims_ID = cu.Claims_ID
-- where cl.Status LIKE 'Approved' 
-- having sum(cl.Claim_amount) > 50000000;

-- Câu 3

-- Phần 5
-- Câu 1
create index idx_policy_status_date on policies(Status, Start_date);

-- Câu 2
-- create or replace view vw_customer_summary (
-- 	vw_Full_name,
--     vw_claims,
-- 	vw_Base_Premium
-- );

-- Phần 6
-- Câu 1
create trigger trg_after_claim_aproved (
	after update on claims
    for each row
);
-- Câu 1
delimiter //
create procedure sp_check_claim_limit (
	in p_claim_id int,
    out p_message varchar(255)
)
begin 
	if () then 
    set p_message 'Mã id không tồn tại'
    end if
end //
delimiter ;