-- SQL PRACTICE LAB | MySQL 8.0+
-- WARNING: drops/recreates tables in sql_practice_lab.
CREATE DATABASE IF NOT EXISTS sql_practice_lab;
USE sql_practice_lab;
SET FOREIGN_KEY_CHECKS=0;
DROP VIEW IF EXISTS vw_customer_order_summary;
DROP VIEW IF EXISTS vw_monthly_sales;
DROP TABLE IF EXISTS audit_log;
DROP TABLE IF EXISTS delivery_events;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;
SET FOREIGN_KEY_CHECKS=1;

CREATE TABLE departments (
 department_id INT PRIMARY KEY AUTO_INCREMENT,
 department_name VARCHAR(60) NOT NULL UNIQUE,
 city VARCHAR(60) NOT NULL
);

CREATE TABLE employees (
 employee_id INT PRIMARY KEY AUTO_INCREMENT,
 first_name VARCHAR(40) NOT NULL,
 last_name VARCHAR(40) NOT NULL,
 email VARCHAR(120) UNIQUE,
 department_id INT,
 manager_id INT NULL,
 job_title VARCHAR(70) NOT NULL,
 salary DECIMAL(10,2) NOT NULL,
 hire_date DATE NOT NULL,
 is_active BOOLEAN NOT NULL DEFAULT TRUE,
 FOREIGN KEY (department_id) REFERENCES departments(department_id),
 FOREIGN KEY (manager_id) REFERENCES employees(employee_id)
);

CREATE TABLE customers (
 customer_id INT PRIMARY KEY AUTO_INCREMENT,
 first_name VARCHAR(50) NOT NULL,
 last_name VARCHAR(50) NOT NULL,
 email VARCHAR(120),
 phone VARCHAR(25),
 city VARCHAR(60),
 signup_date DATE NOT NULL,
 referred_by INT NULL,
 customer_status ENUM('ACTIVE','INACTIVE','BLOCKED') NOT NULL DEFAULT 'ACTIVE',
 FOREIGN KEY (referred_by) REFERENCES customers(customer_id)
);

CREATE TABLE products (
 product_id INT PRIMARY KEY AUTO_INCREMENT,
 product_name VARCHAR(100) NOT NULL,
 category VARCHAR(50) NOT NULL,
 unit_price DECIMAL(10,2) NOT NULL,
 stock_quantity INT NOT NULL DEFAULT 0,
 discontinued BOOLEAN NOT NULL DEFAULT FALSE,
 created_at DATE NOT NULL,
 CHECK(unit_price >= 0),
 CHECK(stock_quantity >= 0)
);

CREATE TABLE orders (
 order_id INT PRIMARY KEY AUTO_INCREMENT,
 customer_id INT NOT NULL,
 sales_rep_id INT NULL,
 order_date DATETIME NOT NULL,
 order_status ENUM('PLACED','PROCESSING','SHIPPED','DELIVERED','CANCELLED','RETURNED') NOT NULL,
 shipping_city VARCHAR(60),
 shipping_fee DECIMAL(8,2) NOT NULL DEFAULT 0,
 discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
 notes VARCHAR(255),
 FOREIGN KEY(customer_id) REFERENCES customers(customer_id),
 FOREIGN KEY(sales_rep_id) REFERENCES employees(employee_id)
);

CREATE TABLE order_items (
 order_item_id INT PRIMARY KEY AUTO_INCREMENT,
 order_id INT NOT NULL,
 product_id INT NOT NULL,
 quantity INT NOT NULL,
 unit_price DECIMAL(10,2) NOT NULL,
 item_discount DECIMAL(10,2) NOT NULL DEFAULT 0,
 FOREIGN KEY(order_id) REFERENCES orders(order_id),
 FOREIGN KEY(product_id) REFERENCES products(product_id),
 CHECK(quantity > 0),
 CHECK(unit_price >= 0),
 CHECK(item_discount >= 0)
);

CREATE TABLE payments (
 payment_id INT PRIMARY KEY AUTO_INCREMENT,
 order_id INT NOT NULL,
 payment_date DATETIME NULL,
 amount DECIMAL(10,2) NOT NULL,
 payment_method ENUM('UPI','CARD','CASH','NETBANKING','WALLET') NOT NULL,
 payment_status ENUM('SUCCESS','PENDING','FAILED','REFUNDED') NOT NULL,
 transaction_ref VARCHAR(80) UNIQUE,
 FOREIGN KEY(order_id) REFERENCES orders(order_id)
);

CREATE TABLE delivery_events (
 event_id INT PRIMARY KEY AUTO_INCREMENT,
 order_id INT NOT NULL,
 event_time DATETIME NOT NULL,
 event_type ENUM('PACKED','PICKED_UP','IN_TRANSIT','OUT_FOR_DELIVERY','DELIVERED','DELIVERY_FAILED','RETURNED') NOT NULL,
 city VARCHAR(60),
 remarks VARCHAR(255),
 FOREIGN KEY(order_id) REFERENCES orders(order_id)
);

CREATE TABLE audit_log (
 audit_id INT PRIMARY KEY AUTO_INCREMENT,
 table_name VARCHAR(60) NOT NULL,
 action_name VARCHAR(20) NOT NULL,
 record_id INT NOT NULL,
 action_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 details VARCHAR(255)
);

INSERT INTO departments(department_name,city) VALUES
('Sales','Pune'),('Engineering','Bengaluru'),('Data','Pune'),
('Operations','Mumbai'),('Finance','Pune'),('Customer Support','Nagpur');

-- Insert managers first so manager_id foreign keys work.
INSERT INTO employees(first_name,last_name,email,department_id,manager_id,job_title,salary,hire_date,is_active) VALUES
('Aarav','Shah','aarav.shah@example.com',1,NULL,'Sales Manager',95000,'2020-02-10',1),
('Meera','Kulkarni','meera.kulkarni@example.com',2,NULL,'Engineering Manager',145000,'2019-06-17',1),
('Rohan','Patil','rohan.patil@example.com',3,NULL,'Data Manager',135000,'2020-09-01',1),
('Nisha','Deshmukh','nisha.deshmukh@example.com',4,NULL,'Operations Manager',90000,'2021-01-11',1),
('Kabir','Joshi','kabir.joshi@example.com',5,NULL,'Finance Manager',110000,'2018-11-05',1),
('Isha','More','isha.more@example.com',6,NULL,'Support Lead',72000,'2022-04-18',1);
INSERT INTO employees(first_name,last_name,email,department_id,manager_id,job_title,salary,hire_date,is_active) VALUES
('Vikram','Rao','vikram.rao@example.com',1,1,'Sales Executive',62000,'2022-03-21',1),
('Ananya','Pawar','ananya.pawar@example.com',1,1,'Sales Executive',68000,'2021-07-12',1),
('Dev','Singh','dev.singh@example.com',2,2,'Backend Developer',105000,'2022-08-08',1),
('Sara','Khan','sara.khan@example.com',2,2,'QA Engineer',82000,'2023-01-16',1),
('Neel','Shinde','neel.shinde@example.com',3,3,'Data Engineer',112000,'2021-10-04',1),
('Priya','Naik','priya.naik@example.com',3,3,'Data Analyst',78000,'2023-06-19',1),
('Om','Jadhav','om.jadhav@example.com',4,4,'Logistics Coordinator',61000,'2022-05-23',1),
('Tara','Bose','tara.bose@example.com',5,5,'Accountant',69000,'2021-12-13',1),
('Yash','Gore','yash.gore@example.com',6,6,'Support Agent',42000,'2024-02-05',1),
('Aditi','Rane','aditi.rane@example.com',6,6,'Support Agent',45000,'2024-04-01',0),
('Kunal','Verma','kunal.verma@example.com',3,3,'Junior Data Engineer',78000,'2024-07-15',1);

INSERT INTO customers(first_name,last_name,email,phone,city,signup_date,referred_by,customer_status) VALUES
('Amit','Sharma','amit.sharma@example.com','9876543210','Pune','2024-01-10',NULL,'ACTIVE'),
('Sneha','Patil','sneha.patil@example.com','9876501234','Mumbai','2024-02-14',1,'ACTIVE'),
('Rahul','Desai','rahul.desai@example.com','9876511111','Nagpur','2024-03-01',1,'ACTIVE'),
('Priyanka','Joshi','priyanka.joshi@example.com','9876522222','Pune','2024-03-18',2,'ACTIVE'),
('Arjun','Mehta','arjun.mehta@example.com',NULL,'Nashik','2024-04-02',NULL,'INACTIVE'),
('Kavya','Kulkarni','kavya.kulkarni@example.com','9876533333','Mumbai','2024-05-22',2,'ACTIVE'),
('Sahil','Kadam','sahil.kadam@example.com','12345','Kolhapur','2024-06-09',NULL,'ACTIVE'),
('Riya','Shah','riya.shah@example.com','9876544444','Pune','2024-07-12',4,'BLOCKED'),
('Aditya','Nair',NULL,NULL,'Nagpur','2024-08-05',NULL,'ACTIVE'),
('Pooja','Mane','pooja.mane@example.com','9876555555','Aurangabad','2024-08-19',3,'ACTIVE'),
('Irfan','Shaikh','irfan.shaikh@example.com','9876566666','Mumbai','2024-09-11',NULL,'ACTIVE'),
('Neha','Chavan','neha.chavan@example.com','9876577777','Pune','2024-10-01',10,'ACTIVE'),
('Manav','Reddy','manav.reddy@example.com','9876588888','Nashik','2024-11-15',NULL,'INACTIVE'),
('Test','Duplicate','amit.sharma@example.com','9999999999','Pune','2025-01-01',NULL,'ACTIVE');

INSERT INTO products(product_name,category,unit_price,stock_quantity,discontinued,created_at) VALUES
('Laptop Pro 14','Electronics',78000,12,0,'2023-10-01'),
('Wireless Mouse','Accessories',799,150,0,'2023-10-10'),
('Mechanical Keyboard','Accessories',2499,70,0,'2023-11-12'),
('USB-C Hub','Accessories',1899,45,0,'2023-12-05'),
('Office Chair','Furniture',8500,20,0,'2024-01-08'),
('Standing Desk','Furniture',22000,8,0,'2024-02-20'),
('27-inch Monitor','Electronics',18500,16,0,'2024-03-11'),
('Webcam HD','Electronics',3299,0,0,'2024-04-03'),
('Notebook Pack','Stationery',299,200,0,'2024-05-17'),
('Old Router','Networking',2499,0,1,'2022-06-01'),
('Noise-Cancelling Headset','Electronics',6999,25,0,'2024-06-21'),
('Ethernet Cable','Networking',399,300,0,'2024-07-14');

INSERT INTO orders(customer_id,sales_rep_id,order_date,order_status,shipping_city,shipping_fee,discount_amount,notes) VALUES
(1,7,'2025-01-03 10:15:00','DELIVERED','Pune',100,500,'First order'),
(2,8,'2025-01-05 14:20:00','DELIVERED','Mumbai',150,0,NULL),
(1,7,'2025-01-15 09:30:00','DELIVERED','Pune',100,250,'Repeat customer'),
(3,7,'2025-02-02 16:05:00','SHIPPED','Nagpur',120,0,'Priority delivery'),
(4,8,'2025-02-11 11:45:00','DELIVERED','Pune',100,300,NULL),
(5,NULL,'2025-02-18 13:10:00','CANCELLED','Nashik',0,0,'Customer cancelled'),
(6,8,'2025-03-01 12:00:00','DELIVERED','Mumbai',150,200,NULL),
(7,7,'2025-03-07 17:25:00','PROCESSING','Kolhapur',130,0,'Address confirmation pending'),
(8,8,'2025-03-21 10:00:00','RETURNED','Pune',100,0,'Returned item'),
(9,NULL,'2025-04-04 18:40:00','PLACED','Nagpur',120,0,NULL),
(10,7,'2025-04-15 09:05:00','DELIVERED','Aurangabad',140,100,NULL),
(11,8,'2025-05-02 15:15:00','DELIVERED','Mumbai',150,0,'Bulk order'),
(12,7,'2025-05-18 11:30:00','SHIPPED','Pune',100,500,NULL),
(1,7,'2025-06-01 08:45:00','DELIVERED','Pune',100,0,'Mid-year purchase'),
(2,8,'2025-06-14 19:10:00','DELIVERED','Mumbai',150,250,NULL),
(3,7,'2025-07-03 13:00:00','CANCELLED','Nagpur',0,0,'Payment failed'),
(4,8,'2025-07-19 12:35:00','DELIVERED','Pune',100,0,NULL),
(6,8,'2025-08-08 10:50:00','DELIVERED','Mumbai',150,300,NULL),
(10,7,'2025-09-12 16:20:00','PROCESSING','Aurangabad',140,0,'Awaiting stock'),
(12,7,'2025-10-05 09:25:00','DELIVERED','Pune',100,100,NULL),
(13,NULL,'2025-10-15 17:45:00','PLACED','Nashik',120,0,'New customer'),
(14,8,'2025-11-02 12:15:00','DELIVERED','Pune',100,0,'Duplicate email test'),
(1,7,'2025-11-21 14:00:00','DELIVERED','Pune',100,750,'Festival offer'),
(11,8,'2025-12-02 10:40:00','SHIPPED','Mumbai',150,0,NULL);

INSERT INTO order_items(order_id,product_id,quantity,unit_price,item_discount) VALUES
(1,1,1,78000,2000),(1,2,2,799,0),(2,5,1,8500,500),(2,9,3,299,0),
(3,3,1,2499,0),(3,4,1,1899,100),(3,2,1,799,0),(4,7,1,18500,0),(4,11,1,6999,500),
(5,6,1,22000,1000),(5,5,2,8500,0),(6,2,1,799,0),(7,1,1,78000,5000),(7,7,1,18500,1000),
(8,9,5,299,0),(8,12,3,399,0),(9,11,1,6999,0),(9,2,1,799,0),(10,3,2,2499,200),
(10,4,1,1899,0),(11,5,1,8500,0),(11,9,10,299,100),(12,1,2,78000,3000),
(12,11,2,6999,0),(12,12,5,399,0),(13,7,1,18500,500),(13,3,1,2499,0),
(14,2,2,799,0),(14,9,4,299,0),(15,6,1,22000,2000),(15,5,1,8500,0),
(16,4,2,1899,0),(17,1,1,78000,0),(17,2,1,799,0),(18,11,2,6999,500),
(18,3,2,2499,0),(19,8,1,3299,0),(19,12,10,399,100),(20,7,2,18500,1000),
(20,4,2,1899,0),(21,9,2,299,0),(22,1,1,78000,0),(22,5,1,8500,500),
(23,6,1,22000,2000),(23,11,1,6999,0),(24,7,2,18500,1000),(24,2,5,799,0);

INSERT INTO payments(order_id,payment_date,amount,payment_method,payment_status,transaction_ref) VALUES
(1,'2025-01-03 10:20:00',79000,'UPI','SUCCESS','TXN-1001'),
(2,'2025-01-05 14:25:00',9000,'CARD','SUCCESS','TXN-1002'),
(3,'2025-01-15 09:35:00',5000,'UPI','SUCCESS','TXN-1003'),
(4,'2025-02-02 16:10:00',26000,'NETBANKING','SUCCESS','TXN-1004'),
(5,'2025-02-11 11:50:00',30000,'CARD','SUCCESS','TXN-1005'),
(6,'2025-02-18 13:15:00',0,'UPI','FAILED','TXN-1006'),
(7,'2025-03-01 12:05:00',95000,'CARD','SUCCESS','TXN-1007'),
(8,NULL,0,'UPI','PENDING','TXN-1008'),
(9,'2025-03-22 10:30:00',7798,'CARD','REFUNDED','TXN-1009'),
(10,NULL,0,'WALLET','PENDING','TXN-1010'),
(11,'2025-04-15 09:10:00',11000,'UPI','SUCCESS','TXN-1011'),
(12,'2025-05-02 15:20:00',170000,'NETBANKING','SUCCESS','TXN-1012'),
(13,'2025-05-18 11:35:00',21000,'CARD','SUCCESS','TXN-1013'),
(14,'2025-06-01 08:50:00',3000,'CASH','SUCCESS','TXN-1014'),
(15,'2025-06-14 19:15:00',28000,'UPI','SUCCESS','TXN-1015'),
(16,'2025-07-03 13:05:00',0,'UPI','FAILED','TXN-1016'),
(17,'2025-07-19 12:40:00',80000,'CARD','SUCCESS','TXN-1017'),
(18,'2025-08-08 10:55:00',16000,'UPI','SUCCESS','TXN-1018'),
(19,NULL,0,'CARD','PENDING','TXN-1019'),
(20,'2025-10-05 09:30:00',40000,'UPI','SUCCESS','TXN-1020'),
(22,'2025-11-02 12:20:00',87000,'CARD','SUCCESS','TXN-1022'),
(23,'2025-11-21 14:05:00',26000,'UPI','SUCCESS','TXN-1023'),
(24,'2025-12-02 10:45:00',45000,'NETBANKING','SUCCESS','TXN-1024');

INSERT INTO delivery_events(order_id,event_time,event_type,city,remarks) VALUES
(1,'2025-01-03 12:00:00','PACKED','Pune','Packed at warehouse'),
(1,'2025-01-04 08:00:00','PICKED_UP','Pune','Courier collected'),
(1,'2025-01-04 16:30:00','IN_TRANSIT','Mumbai','Hub scan'),
(1,'2025-01-05 10:00:00','DELIVERED','Pune','Delivered'),
(2,'2025-01-05 16:00:00','PACKED','Mumbai','Packed'),
(2,'2025-01-06 09:00:00','OUT_FOR_DELIVERY','Mumbai','Out for delivery'),
(2,'2025-01-06 14:00:00','DELIVERED','Mumbai','Delivered'),
(4,'2025-02-02 18:00:00','PACKED','Pune','Packed'),
(4,'2025-02-03 09:00:00','PICKED_UP','Pune','Picked up'),
(4,'2025-02-04 11:30:00','IN_TRANSIT','Nagpur','At regional hub'),
(5,'2025-02-11 13:00:00','PACKED','Pune','Packed'),
(5,'2025-02-12 10:00:00','OUT_FOR_DELIVERY','Pune','Out for delivery'),
(5,'2025-02-12 12:15:00','DELIVERED','Pune','Delivered'),
(7,'2025-03-01 15:00:00','PACKED','Mumbai','Packed'),
(7,'2025-03-02 09:30:00','PICKED_UP','Mumbai','Picked up'),
(7,'2025-03-03 17:30:00','DELIVERED','Mumbai','Delivered'),
(9,'2025-03-21 13:00:00','PACKED','Pune','Packed'),
(9,'2025-03-22 09:00:00','DELIVERY_FAILED','Pune','Customer unavailable'),
(9,'2025-03-23 11:00:00','RETURNED','Pune','Returned'),
(12,'2025-05-02 17:00:00','PACKED','Mumbai','Packed'),
(12,'2025-05-03 10:00:00','PICKED_UP','Mumbai','Picked up'),
(12,'2025-05-04 14:00:00','IN_TRANSIT','Pune','At hub');

CREATE VIEW vw_customer_order_summary AS
SELECT c.customer_id, CONCAT(c.first_name,' ',c.last_name) AS customer_name, c.city,
       COUNT(DISTINCT o.order_id) AS order_count,
       COALESCE(SUM(CASE WHEN o.order_status <> 'CANCELLED'
         THEN oi.quantity*oi.unit_price-oi.item_discount ELSE 0 END),0) AS item_value
FROM customers c
LEFT JOIN orders o ON o.customer_id=c.customer_id
LEFT JOIN order_items oi ON oi.order_id=o.order_id
GROUP BY c.customer_id,c.first_name,c.last_name,c.city;

CREATE VIEW vw_monthly_sales AS
SELECT DATE_FORMAT(o.order_date,'%Y-%m') AS sales_month,
       COUNT(DISTINCT o.order_id) AS order_count,
       SUM(oi.quantity*oi.unit_price-oi.item_discount) AS gross_item_revenue
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
WHERE o.order_status NOT IN ('CANCELLED','RETURNED')
GROUP BY DATE_FORMAT(o.order_date,'%Y-%m');

DELIMITER $$
CREATE FUNCTION fn_discounted_price(p_price DECIMAL(10,2), p_discount_percent DECIMAL(5,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
NO SQL
BEGIN
  RETURN ROUND(p_price*(1-p_discount_percent/100),2);
END$$

CREATE PROCEDURE sp_customer_orders(IN p_customer_id INT)
READS SQL DATA
BEGIN
  SELECT o.order_id,o.order_date,o.order_status,
         COALESCE(SUM(oi.quantity*oi.unit_price-oi.item_discount),0) AS item_total
  FROM orders o LEFT JOIN order_items oi ON oi.order_id=o.order_id
  WHERE o.customer_id=p_customer_id
  GROUP BY o.order_id,o.order_date,o.order_status
  ORDER BY o.order_date;
END$$

CREATE TRIGGER trg_products_price_update
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
  IF OLD.unit_price <> NEW.unit_price THEN
    INSERT INTO audit_log(table_name,action_name,record_id,details)
    VALUES('products','UPDATE',NEW.product_id,
           CONCAT('Price changed from ',OLD.unit_price,' to ',NEW.unit_price));
  END IF;
END$$
DELIMITER ;

-- Row-count verification
SELECT 'departments' AS table_name,COUNT(*) AS row_count FROM departments
UNION ALL SELECT 'employees',COUNT(*) FROM employees
UNION ALL SELECT 'customers',COUNT(*) FROM customers
UNION ALL SELECT 'products',COUNT(*) FROM products
UNION ALL SELECT 'orders',COUNT(*) FROM orders
UNION ALL SELECT 'order_items',COUNT(*) FROM order_items
UNION ALL SELECT 'payments',COUNT(*) FROM payments
UNION ALL SELECT 'delivery_events',COUNT(*) FROM delivery_events;

-- Optional tests:
-- SELECT fn_discounted_price(1000,15);
-- CALL sp_customer_orders(1);
-- SELECT * FROM vw_customer_order_summary;
-- SELECT * FROM vw_monthly_sales ORDER BY sales_month;
-- UPDATE products SET unit_price=unit_price+1 WHERE product_id=2;
-- SELECT * FROM audit_log;
-- TCL practice:
-- START TRANSACTION;
-- UPDATE products SET stock_quantity=stock_quantity-1 WHERE product_id=2;
-- ROLLBACK;
