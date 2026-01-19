create database quanlydonhang;
use  quanlydonhang;

create table Customers (
     customer_id int auto_increment primary key,
     customer_name varchar(100) not null,
     phone varchar(20) not null unique,
     address varchar(255)
);

create table Products (
	product_id int auto_increment primary key,
    product_name varchar(100) not null unique,
    price decial(10,2) not null,
    quantity int not null check (quantity >-0),
    category varchar(50) not null 
);

create table Employees (
	employee_id int auto_increment primary key,
    employee_name varchar(100) not null unique,
    birthday date,
   position varchar(50) not null,
   salary decimal (10,2) not null,
   revenue decimal(10,2) default 0
);



create table Orders (
	order_id int auto_increment primary key,
     customer_id int,
     employee_id int,
   order_date DATETIME DEFAULT CURRENT_TIMESTAMP,-- ngày tạo
    total_amount DECIMAL(10,2) DEFAULT 0,          -- tổng tiền
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
);


CREATE TABLE OrderDetails (
    order_detail_id INT AUTO_INCREMENT PRIMARY KEY,-- mã ct
    order_id INT,                                 -- fk order
    product_id INT,                               -- fk product
    quantity INT NOT NULL CHECK (quantity > 0),    -- số lượng
    unit_price DECIMAL(10,2) NOT NULL,             -- giá lúc mua
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- thêm email cho customer
alter table Customers add email varchar(100) not null unique;

-- xoá birthday khỏ employee
alter table Employees drop column birthday ;

-- INSERT DỮ LIỆU MẪU

INSERT INTO Customers(customer_name,phone,email,address) VALUES
('An','0901','an@gmail.com','HN'),
('Binh','0902','binh@gmail.com','HCM'),
('Chi','0903','chi@gmail.com','DN'),
('Dung','0904','dung@gmail.com','Hue'),
('Em','0905','em@gmail.com','CT');

INSERT INTO Products(product_name,price,quantity,category) VALUES
('Laptop',1000,200,'IT'),
('Mouse',20,500,'IT'),
('Keyboard',50,300,'IT'),
('Screen',200,150,'IT'),
('USB',10,800,'IT');

INSERT INTO Employees(employee_name,position,salary) VALUES
('Nam','Manager',1000),
('Lan','Sale',800),
('Minh','Sale',750),
('Hoa','Sale',700),
('Tung','Sale',650);

INSERT INTO Orders(customer_id,employee_id) VALUES
(1,1),(2,2),(3,3),(1,2),(4,1);

INSERT INTO OrderDetails(order_id,product_id,quantity,unit_price) VALUES
(1,1,2,1000),
(1,2,5,20),
(2,3,3,50),
(3,4,1,200),
(4,5,10,10);



-- VIEW
-- danh sach don hang
create view view_order_list as
select o.order_id,
c.customer_name, e.employee_name,o.total_amount,o.order_date
from Orders o
join Customers c on o.customer_id=c.customer_id
join Employees e on o.employee_id=e.employee_id
order by o.order_date desc;

-- chi tiet don hang- san pham
create view view_order_detail_product as
select  od.order_detail_id,
       p.product_name,
       od.quantity,
       od.unit_price
FROM OrderDetails od
join Products p on od.product_id=p.product_id
order by od.quantity desc;

--  thủ tục lưu trữ
-- 9.1 Tạo thủ tục có tên proc_insert_employee nhận vào các thông tin cần thiết (trừ mã
-- nhân viên và tổng doanh thu) , thực hiện thêm mới dữ liệu vào bảng nhân viên và trả
-- về mã nhân viên vừa mới thêm.
delimiter $$
create procedure proc_insert_employee (
  in p_name varchar(100),
  in p_position varchar(50),
  in p_salary decimal(10,2),
  out p_id int
  )
  begin
    insert into Employees(employee_name,position,salary)
    VALUES(p_name,p_position,p_salary);
       set p_id=last_insert_id();
  end $$
-- 9.2 Tạo thủ tục có tên proc_get_orderdetails lọc những chi tiết đơn hàng dựa theo
-- mã đặt hàng.
create procedure  proc_get_orderdetails(IN p_order_id INT)
begin
  select * from OrderDetails
  where order_id=p_order_id;
end $$
-- 9.3 Tạo thủ tục có tên proc_cal_total_amount_by_order nhận vào tham số là mã
-- đơn hàng và trả về số lượng loại sản phẩm trong đơn hàng đó.
CREATE PROCEDURE proc_cal_total_amount_by_order(IN p_order_id INT)
BEGIN
    SELECT COUNT(DISTINCT product_id) total_products
    FROM OrderDetails
    WHERE order_id = p_order_id;
END$$

ạo trigger
-- Tạo trigger có tên trigger_after_insert_order_details để tự động cập nhật số lượng
-- sản phẩm trong kho mỗi khi thêm một chi tiết đơn hàng mới. Nếu số lượng trong kho
-- không đủ thì ném ra thông báo lỗi “Số lượng sản phẩm trong kho không đủ” và hủy
-- thao tác chèn.
-- Câu 11 - Quản lý transaction
-- Tạo một thủ tục có tên proc_insert_order_details nhận vào tham số là mã đơn hàng,
-- mã sản phẩm, số lượng và giá sản phẩm. Sử dụng transaction thực hiện các yêu cầu