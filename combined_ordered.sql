CREATE DATABASE computer_store_db;
USE computer_store_db;
-- 1. Customer
CREATE TABLE customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50),
    phone VARCHAR(15),
    email VARCHAR(50),
    address VARCHAR(100)
);

-- 2. Supplier
CREATE TABLE supplier (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50),
    phone VARCHAR(15),
    email VARCHAR(50),
    company_name VARCHAR(50)
);

-- 3. Product
CREATE TABLE product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100),
    brand VARCHAR(50),
    category VARCHAR(50),
    price INT
);

-- 4. Purchase
CREATE TABLE purchase (
    purchase_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_id INT,
    product_id INT,
    quantity INT,
    purchase_date DATE,
    FOREIGN KEY (supplier_id) REFERENCES supplier(supplier_id),
    FOREIGN KEY (product_id) REFERENCES product(product_id)
);

-- 5. Sales
CREATE TABLE sales (
    sale_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    quantity INT,
    sale_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
    FOREIGN KEY (product_id) REFERENCES product(product_id)
);

-- 6. Stock
CREATE TABLE stock (
    stock_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    available_quantity INT,
    FOREIGN KEY (product_id) REFERENCES product(product_id)
);

-- Retail Customer
CREATE TABLE retail_customer (
    retail_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50),
    phone VARCHAR(15),
    email VARCHAR(50),
    address VARCHAR(100)
);

-- Wholesale Customer
CREATE TABLE wholesale_customer (
    wholesale_id INT AUTO_INCREMENT PRIMARY KEY,
    business_name VARCHAR(100),
    contact_person VARCHAR(50),
    phone VARCHAR(15),
    email VARCHAR(50),
    address VARCHAR(100),
    discount_percent INT
);

-- Online Sales
CREATE TABLE online_sales (
    online_sale_id INT AUTO_INCREMENT PRIMARY KEY,
    retail_id INT,
    product_id INT,
    quantity INT,
    sale_date DATE,
    payment_method VARCHAR(50),
    FOREIGN KEY (retail_id) REFERENCES retail_customer(retail_id),
    FOREIGN KEY (product_id) REFERENCES product(product_id)
);

-- Offline Sales
CREATE TABLE offline_sales (
    offline_sale_id INT AUTO_INCREMENT PRIMARY KEY,
    wholesale_id INT,
    product_id INT,
    quantity INT,
    sale_date DATE,
    payment_method VARCHAR(50),
    FOREIGN KEY (wholesale_id) REFERENCES wholesale_customer(wholesale_id),
    FOREIGN KEY (product_id) REFERENCES product(product_id)
);

-- Retail Bill
CREATE TABLE retail_bill (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    online_sale_id INT,
    total_amount DECIMAL(10,2),
    gst DECIMAL(10,2),
    FOREIGN KEY (online_sale_id) REFERENCES online_sales(online_sale_id)
);

-- Wholesale Bill
CREATE TABLE wholesale_bill (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    offline_sale_id INT,
    discount DECIMAL(10,2),
    gst DECIMAL(10,2),
    total_amount DECIMAL(10,2),
    FOREIGN KEY (offline_sale_id) REFERENCES offline_sales(offline_sale_id)
);

-- Insert Customers
INSERT INTO customer (name, phone, email, address) VALUES
('Aditya Kulkarni', '9876500001', 'aditya1@gmail.com', 'Mumbai'),
('Rohan Deshmukh', '9876500002', 'rohan2@gmail.com', 'Pune'),
('Siddharth Jain', '9876500003', 'sid3@gmail.com', 'Delhi'),
('Varun Khanna', '9876500004', 'varun4@gmail.com', 'Chandigarh'),
('Nikhil Agarwal', '9876500005', 'nikhil5@gmail.com', 'Jaipur'),
('Ayush Srivastava', '9876500006', 'ayush6@gmail.com', 'Lucknow'),
('Kunal Shah', '9876500007', 'kunal7@gmail.com', 'Ahmedabad'),
('Ritesh Patil', '9876500008', 'ritesh8@gmail.com', 'Kolhapur'),
('Aman Verma', '9876500009', 'aman9@gmail.com', 'Kanpur'),
('Harshit Bansal', '9876500010', 'harshit10@gmail.com', 'Noida'),

('Neeraj Gupta', '9876500011', 'neeraj11@gmail.com', 'Ghaziabad'),
('Vivek Mishra', '9876500012', 'vivek12@gmail.com', 'Varanasi'),
('Ankit Sharma', '9876500013', 'ankit13@gmail.com', 'Bhopal'),
('Deepanshu Yadav', '9876500014', 'deep14@gmail.com', 'Patna'),
('Mohit Arora', '9876500015', 'mohit15@gmail.com', 'Amritsar'),
('Saurabh Tiwari', '9876500016', 'saurabh16@gmail.com', 'Indore'),
('Rahul Choudhary', '9876500017', 'rahul17@gmail.com', 'Nagpur'),
('Gaurav Saxena', '9876500018', 'gaurav18@gmail.com', 'Agra'),
('Piyush Mehta', '9876500019', 'piyush19@gmail.com', 'Surat'),
('Yash Gupta', '9876500020', 'yash20@gmail.com', 'Rajkot'),

('Arnav Kapoor', '9876500021', 'arnav21@gmail.com', 'Delhi'),
('Dhruv Malhotra', '9876500022', 'dhruv22@gmail.com', 'Gurgaon'),
('Kabir Singh', '9876500023', 'kabir23@gmail.com', 'Jalandhar'),
('Lakshay Jain', '9876500024', 'lakshay24@gmail.com', 'Udaipur'),
('Manav Batra', '9876500025', 'manav25@gmail.com', 'Ludhiana'),
('Naman Sethi', '9876500026', 'naman26@gmail.com', 'Panipat'),
('Pranav Reddy', '9876500027', 'pranav27@gmail.com', 'Hyderabad'),
('Raghav Iyer', '9876500028', 'raghav28@gmail.com', 'Chennai'),
('Shivam Nair', '9876500029', 'shivam29@gmail.com', 'Kochi'),
('Tejas Kulkarni', '9876500030', 'tejas30@gmail.com', 'Nashik'),

('Uday Shetty', '9876500031', 'uday31@gmail.com', 'Mangalore'),
('Vikrant Pawar', '9876500032', 'vikrant32@gmail.com', 'Satara'),
('Yogesh Chavan', '9876500033', 'yogesh33@gmail.com', 'Solapur'),
('Zaid Khan', '9876500034', 'zaid34@gmail.com', 'Bhopal'),
('Aftab Ansari', '9876500035', 'aftab35@gmail.com', 'Patna'),
('Bilal Shaikh', '9876500036', 'bilal36@gmail.com', 'Mumbai'),
('Farhan Qureshi', '9876500037', 'farhan37@gmail.com', 'Delhi'),
('Imran Pathan', '9876500038', 'imran38@gmail.com', 'Ahmedabad'),
('Junaid Mirza', '9876500039', 'junaid39@gmail.com', 'Hyderabad'),
('Kasim Ali', '9876500040', 'kasim40@gmail.com', 'Lucknow'),

('Ayesha Khan', '9876500041', 'ayesha41@gmail.com', 'Delhi'),
('Priyanka Chopra', '9876500042', 'priyanka42@gmail.com', 'Mumbai'),
('Snehal Patwardhan', '9876500043', 'snehal43@gmail.com', 'Pune'),
('Kavya Nair', '9876500044', 'kavya44@gmail.com', 'Kochi'),
('Ishita Banerjee', '9876500045', 'ishita45@gmail.com', 'Kolkata'),
('Riya Mehta', '9876500046', 'riya46@gmail.com', 'Surat'),
('Ananya Reddy', '9876500047', 'ananya47@gmail.com', 'Hyderabad'),
('Meghna Iyer', '9876500048', 'meghna48@gmail.com', 'Chennai'),
('Tanisha Gupta', '9876500049', 'tanisha49@gmail.com', 'Delhi'),
('Pallavi Sharma', '9876500050', 'pallavi50@gmail.com', 'Jaipur'),

('Sonal Verma', '9876500051', 'sonal51@gmail.com', 'Lucknow'),
('Neha Kapoor', '9876500052', 'neha52@gmail.com', 'Chandigarh'),
('Komal Jain', '9876500053', 'komal53@gmail.com', 'Indore'),
('Ritika Singh', '9876500054', 'ritika54@gmail.com', 'Patna'),
('Shalini Mishra', '9876500055', 'shalini55@gmail.com', 'Varanasi'),
('Divya Agarwal', '9876500056', 'divya56@gmail.com', 'Noida'),
('Pooja Bansal', '9876500057', 'pooja57@gmail.com', 'Delhi'),
('Nikita Sethi', '9876500058', 'nikita58@gmail.com', 'Gurgaon'),
('Simran Kaur', '9876500059', 'simran59@gmail.com', 'Amritsar'),
('Harleen Gill', '9876500060', 'harleen60@gmail.com', 'Ludhiana'),

('Jaspreet Singh', '9876500061', 'jaspreet61@gmail.com', 'Amritsar'),
('Gurpreet Kaur', '9876500062', 'gurpreet62@gmail.com', 'Patiala'),
('Manpreet Singh', '9876500063', 'manpreet63@gmail.com', 'Jalandhar'),
('Baljeet Kaur', '9876500064', 'baljeet64@gmail.com', 'Ludhiana'),
('Sukhdeep Singh', '9876500065', 'sukhdeep65@gmail.com', 'Bathinda'),
('Paramjit Kaur', '9876500066', 'paramjit66@gmail.com', 'Mohali'),
('Rajdeep Singh', '9876500067', 'rajdeep67@gmail.com', 'Chandigarh'),
('Navjot Kaur', '9876500068', 'navjot68@gmail.com', 'Patiala'),
('Amardeep Singh', '9876500069', 'amar69@gmail.com', 'Amritsar'),
('Kuldeep Kaur', '9876500070', 'kuldeep70@gmail.com', 'Ludhiana'),

('Rakesh Yadav', '9876500071', 'rakesh71@gmail.com', 'Patna'),
('Mukesh Kumar', '9876500072', 'mukesh72@gmail.com', 'Gaya'),
('Sanjay Paswan', '9876500073', 'sanjay73@gmail.com', 'Muzaffarpur'),
('Dinesh Thakur', '9876500074', 'dinesh74@gmail.com', 'Darbhanga'),
('Ashok Mahto', '9876500075', 'ashok75@gmail.com', 'Bhagalpur'),
('Sunil Mandal', '9876500076', 'sunil76@gmail.com', 'Purnia'),
('Rajesh Chaudhary', '9876500077', 'rajesh77@gmail.com', 'Sitamarhi'),
('Kamal Yadav', '9876500078', 'kamal78@gmail.com', 'Samastipur'),
('Vijay Singh', '9876500079', 'vijay79@gmail.com', 'Arrah'),
('Ajit Kumar', '9876500080', 'ajit80@gmail.com', 'Begusarai'),

('Sameer Sheikh', '9876500081', 'sameer81@gmail.com', 'Mumbai'),
('Faiz Alam', '9876500082', 'faiz82@gmail.com', 'Delhi'),
('Nadeem Khan', '9876500083', 'nadeem83@gmail.com', 'Lucknow'),
('Salman Qureshi', '9876500084', 'salman84@gmail.com', 'Hyderabad'),
('Wasim Akhtar', '9876500085', 'wasim85@gmail.com', 'Bangalore'),
('Aslam Shaikh', '9876500086', 'aslam86@gmail.com', 'Pune'),
('Shahid Ansari', '9876500087', 'shahid87@gmail.com', 'Surat'),
('Irfan Pathan', '9876500088', 'irfan88@gmail.com', 'Vadodara'),
('Tariq Hussain', '9876500089', 'tariq89@gmail.com', 'Bhopal'),
('Rehan Siddiqui', '9876500090', 'rehan90@gmail.com', 'Indore'),

('Aarav Mehta', '9876500091', 'aarav91@gmail.com', 'Mumbai'),
('Vivaan Shah', '9876500092', 'vivaan92@gmail.com', 'Ahmedabad'),
('Advik Gupta', '9876500093', 'advik93@gmail.com', 'Delhi'),
('Vihaan Kapoor', '9876500094', 'vihaan94@gmail.com', 'Chandigarh'),
('Arjun Nair', '9876500095', 'arjun95@gmail.com', 'Kochi'),
('Krishna Iyer', '9876500096', 'krishna96@gmail.com', 'Chennai'),
('Ishaan Reddy', '9876500097', 'ishaan97@gmail.com', 'Hyderabad'),
('Atharv Patil', '9876500098', 'atharv98@gmail.com', 'Pune'),
('Reyansh Jain', '9876500099', 'reyansh99@gmail.com', 'Jaipur'),
('Shaurya Singh', '9876500100', 'shaurya100@gmail.com', 'Lucknow');

-- Insert Suppliers
INSERT INTO supplier (name, phone, email, company_name) VALUES
('Ravi Traders', '9012345678', 'ravi@traders.com', 'Ravi Computers'),
('Tech World', '9090909090', 'tech@world.com', 'Tech World Pvt Ltd'),
('Sharma Supplies', '9123456781', 'sharma1@gmail.com', 'Sharma Electronics'),
('Global Tech', '9123456782', 'global2@gmail.com', 'Global Tech Pvt Ltd'),
('Patil Distributors', '9123456783', 'patil3@gmail.com', 'Patil Distributors'),
('Modern Systems', '9123456784', 'modern4@gmail.com', 'Modern Systems Ltd'),
('Prime Electronics', '9123456785', 'prime5@gmail.com', 'Prime Electronics'),
('Elite Traders', '9123456786', 'elite6@gmail.com', 'Elite Traders Co'),
('Smart Solutions', '9123456787', 'smart7@gmail.com', 'Smart Solutions Pvt Ltd'),
('Digital Hub', '9123456788', 'digital8@gmail.com', 'Digital Hub India'),

('Future Tech', '9123456789', 'future9@gmail.com', 'Future Tech Systems'),
('City Suppliers', '9234567890', 'city10@gmail.com', 'City Suppliers Ltd'),
('Mega Electronics', '9234567891', 'mega11@gmail.com', 'Mega Electronics'),
('National Traders', '9234567892', 'national12@gmail.com', 'National Traders'),
('Bright Systems', '9234567893', 'bright13@gmail.com', 'Bright Systems Pvt Ltd'),
('Super Tech', '9234567894', 'super14@gmail.com', 'Super Tech India'),
('Apex Distributors', '9234567895', 'apex15@gmail.com', 'Apex Distributors'),
('NextGen Supplies', '9234567896', 'nextgen16@gmail.com', 'NextGen Supplies'),
('Om Electronics', '9234567897', 'om17@gmail.com', 'Om Electronics'),
('Star Traders', '9234567898', 'star18@gmail.com', 'Star Traders'),

('Sunrise Tech', '9234567899', 'sunrise19@gmail.com', 'Sunrise Technologies'),
('BlueSky Systems', '9345678900', 'bluesky20@gmail.com', 'BlueSky Systems'),
('Infinity Traders', '9345678901', 'infinity21@gmail.com', 'Infinity Traders'),
('Vertex Solutions', '9345678902', 'vertex22@gmail.com', 'Vertex Solutions'),
('Galaxy Electronics', '9345678903', 'galaxy23@gmail.com', 'Galaxy Electronics');

-- Insert Products
INSERT INTO product (product_name, brand, category, price) VALUES
('Laptop', 'HP', 'Computer', 55000),
('Mouse', 'Logitech', 'Accessory', 800),
('Keyboard', 'Dell', 'Accessory', 1200);
-- More Products
INSERT INTO product (product_name, brand, category, price) VALUES
('Monitor', 'Samsung', 'Computer', 15000),
('Printer', 'Canon', 'Computer', 8500),
('Tablet', 'Apple', 'Electronics', 45000),
('Smartphone', 'Samsung', 'Electronics', 30000),
('Headphones', 'Sony', 'Accessory', 2500),
('Speakers', 'JBL', 'Accessory', 3200),
('Webcam', 'Logitech', 'Accessory', 2200),
('External HDD', 'Seagate', 'Storage', 5000),
('SSD', 'Kingston', 'Storage', 6000),
('Router', 'TP-Link', 'Networking', 1800),
('Switch', 'Cisco', 'Networking', 7000),
('Graphics Card', 'NVIDIA', 'Computer', 25000),
('RAM 8GB', 'Corsair', 'Computer', 3200),
('RAM 16GB', 'G.Skill', 'Computer', 6500),
('Power Bank', 'Mi', 'Accessory', 1200),
('Smart Watch', 'Apple', 'Wearable', 35000),
('Fitness Band', 'Fitbit', 'Wearable', 8000),
('Projector', 'Epson', 'Electronics', 40000),
('Microphone', 'Blue', 'Accessory', 9000),
('Gaming Chair', 'Green Soul', 'Furniture', 12000),
('Desk Lamp', 'Philips', 'Home', 1500),
('USB Cable', 'Anker', 'Accessory', 500),
('Charger', 'Samsung', 'Accessory', 1200),
('Laptop Stand', 'Portronics', 'Accessory', 900),
('Cooling Pad', 'Cooler Master', 'Accessory', 2000),
('Keyboard Mechanical', 'Redragon', 'Accessory', 3500),
('Mouse Pad', 'SteelSeries', 'Accessory', 700);

INSERT INTO product (product_name, brand, category, price) VALUES
('Macbook', 'Apple', 'Computer', 75000);
-- Insert Stock
INSERT INTO stock (product_id, available_quantity) VALUES
(1, 10),
(2, 50),
(3, 40);

INSERT INTO stock (product_id, available_quantity) VALUES
(4, 50);

INSERT INTO stock (product_id, available_quantity) VALUES
(1, 10),
(2, 50),
(3, 40),
(4, 25),
(5, 30),
(6, 15),
(7, 60),
(8, 45),
(9, 20),
(10, 35),
(11, 18),
(12, 22),
(13, 12),
(14, 28),
(15, 33),
(16, 55),
(17, 26),
(18, 14),
(19, 19),
(20, 10),
(21, 16),
(22, 24),
(23, 38),
(24, 42),
(25, 27),
(26, 31),
(27, 21),
(28, 17),
(29, 29),
(30, 23);
-- Insert Purchase
INSERT INTO purchase (supplier_id, product_id, quantity, purchase_date) VALUES
(1, 1, 5, '2026-01-05'),
(2, 2, 20, '2026-01-06');

-- Insert Sales
INSERT INTO sales (customer_id, product_id, quantity, sale_date) VALUES
(1, 1, 1, '2026-01-10'),
(2, 2, 2, '2026-01-11'),
(3, 3, 1, '2026-01-12');

-- Retail Customers
INSERT INTO retail_customer (name, phone, email, address) VALUES
('Aarav Sharma','9000000001','aarav.sharma@gmail.com','Mumbai'),
('Vivaan Patel','9000000002','vivaan.patel@gmail.com','Ahmedabad'),
('Aditya Verma','9000000003','aditya.verma@gmail.com','Delhi'),
('Vihaan Singh','9000000004','vihaan.singh@gmail.com','Lucknow'),
('Arjun Mehta','9000000005','arjun.mehta@gmail.com','Surat'),
('Reyansh Gupta','9000000006','reyansh.gupta@gmail.com','Jaipur'),
('Krishna Iyer','9000000007','krishna.iyer@gmail.com','Chennai'),
('Ishaan Nair','9000000008','ishaan.nair@gmail.com','Kochi'),
('Shaurya Kulkarni','9000000009','shaurya.kulkarni@gmail.com','Pune'),
('Atharv Reddy','9000000010','atharv.reddy@gmail.com','Hyderabad'),

('Rudra Mishra','9000000011','rudra.mishra@gmail.com','Patna'),
('Kabir Jain','9000000012','kabir.jain@gmail.com','Indore'),
('Dhruv Bansal','9000000013','dhruv.bansal@gmail.com','Bhopal'),
('Ayaan Khan','9000000014','ayaan.khan@gmail.com','Delhi'),
('Arnav Kapoor','9000000015','arnav.kapoor@gmail.com','Chandigarh'),
('Yash Thakur','9000000016','yash.thakur@gmail.com','Shimla'),
('Kunal Shah','9000000017','kunal.shah@gmail.com','Rajkot'),
('Rohan Patil','9000000018','rohan.patil@gmail.com','Kolhapur'),
('Siddharth Das','9000000019','siddharth.das@gmail.com','Kolkata'),
('Manav Arora','9000000020','manav.arora@gmail.com','Amritsar'),

('Nikhil Tiwari','9000000021','nikhil.tiwari@gmail.com','Varanasi'),
('Ayush Srivastava','9000000022','ayush.srivastava@gmail.com','Prayagraj'),
('Harshit Agarwal','9000000023','harshit.agarwal@gmail.com','Noida'),
('Mohit Saini','9000000024','mohit.saini@gmail.com','Dehradun'),
('Gaurav Yadav','9000000025','gaurav.yadav@gmail.com','Kanpur'),
('Piyush Saxena','9000000026','piyush.saxena@gmail.com','Agra'),
('Ritesh Pawar','9000000027','ritesh.pawar@gmail.com','Nagpur'),
('Tejas Deshmukh','9000000028','tejas.deshmukh@gmail.com','Nashik'),
('Uday Shetty','9000000029','uday.shetty@gmail.com','Mangalore'),
('Vikram Chavan','9000000030','vikram.chavan@gmail.com','Solapur'),

('Aisha Khan','9000000031','aisha.khan@gmail.com','Mumbai'),
('Priya Nair','9000000032','priya.nair@gmail.com','Kochi'),
('Sneha Reddy','9000000033','sneha.reddy@gmail.com','Hyderabad'),
('Kavya Iyer','9000000034','kavya.iyer@gmail.com','Chennai'),
('Ananya Mehta','9000000035','ananya.mehta@gmail.com','Ahmedabad'),
('Riya Sharma','9000000036','riya.sharma@gmail.com','Delhi'),
('Pooja Verma','9000000037','pooja.verma@gmail.com','Lucknow'),
('Neha Kapoor','9000000038','neha.kapoor@gmail.com','Chandigarh'),
('Ishita Das','9000000039','ishita.das@gmail.com','Kolkata'),
('Simran Kaur','9000000040','simran.kaur@gmail.com','Amritsar'),

('Tanvi Kulkarni','9000000041','tanvi.kulkarni@gmail.com','Pune'),
('Komal Shah','9000000042','komal.shah@gmail.com','Surat'),
('Divya Bansal','9000000043','divya.bansal@gmail.com','Jaipur'),
('Ritika Singh','9000000044','ritika.singh@gmail.com','Bhopal'),
('Shalini Mishra','9000000045','shalini.mishra@gmail.com','Patna'),
('Megha Gupta','9000000046','megha.gupta@gmail.com','Noida'),
('Nikita Sethi','9000000047','nikita.sethi@gmail.com','Gurgaon'),
('Pallavi Jain','9000000048','pallavi.jain@gmail.com','Udaipur'),
('Sonal Arora','9000000049','sonal.arora@gmail.com','Ludhiana'),
('Harleen Gill','9000000050','harleen.gill@gmail.com','Jalandhar');
INSERT INTO retail_customer (name, phone, email, address) VALUES
('Rakesh Malhotra','9000000051','rakesh.malhotra@gmail.com','Delhi'),
('Sanjay Kulkarni','9000000052','sanjay.kulkarni@gmail.com','Pune'),
('Deepak Yadav','9000000053','deepak.yadav@gmail.com','Lucknow'),
('Anil Joshi','9000000054','anil.joshi@gmail.com','Nagpur'),
('Vivek Sharma','9000000055','vivek.sharma@gmail.com','Jaipur'),
('Rajesh Khanna','9000000056','rajesh.khanna@gmail.com','Amritsar'),
('Suresh Reddy','9000000057','suresh.reddy@gmail.com','Hyderabad'),
('Mahesh Gupta','9000000058','mahesh.gupta@gmail.com','Kanpur'),
('Sunil Verma','9000000059','sunil.verma@gmail.com','Agra'),
('Kishore Nair','9000000060','kishore.nair@gmail.com','Kochi'),

('Pankaj Mehta','9000000061','pankaj.mehta@gmail.com','Ahmedabad'),
('Dinesh Patel','9000000062','dinesh.patel@gmail.com','Surat'),
('Mukesh Jain','9000000063','mukesh.jain@gmail.com','Indore'),
('Naresh Bansal','9000000064','naresh.bansal@gmail.com','Bhopal'),
('Ajit Singh','9000000065','ajit.singh@gmail.com','Chandigarh'),
('Harish Tiwari','9000000066','harish.tiwari@gmail.com','Varanasi'),
('Gopal Mishra','9000000067','gopal.mishra@gmail.com','Patna'),
('Ravindra Chauhan','9000000068','ravindra.chauhan@gmail.com','Dehradun'),
('Ashish Srivastava','9000000069','ashish.srivastava@gmail.com','Noida'),
('Manoj Saxena','9000000070','manoj.saxena@gmail.com','Meerut'),

('Ritu Sharma','9000000071','ritu.sharma@gmail.com','Delhi'),
('Anita Verma','9000000072','anita.verma@gmail.com','Lucknow'),
('Sunita Yadav','9000000073','sunita.yadav@gmail.com','Kanpur'),
('Kiran Patel','9000000074','kiran.patel@gmail.com','Ahmedabad'),
('Rekha Gupta','9000000075','rekha.gupta@gmail.com','Jaipur'),
('Sarita Singh','9000000076','sarita.singh@gmail.com','Bhopal'),
('Meena Nair','9000000077','meena.nair@gmail.com','Kochi'),
('Lata Iyer','9000000078','lata.iyer@gmail.com','Chennai'),
('Shobha Kulkarni','9000000079','shobha.kulkarni@gmail.com','Pune'),
('Geeta Desai','9000000080','geeta.desai@gmail.com','Surat'),

('Pooja Sharma','9000000081','pooja.sharma@gmail.com','Delhi'),
('Nisha Verma','9000000082','nisha.verma@gmail.com','Lucknow'),
('Rashmi Singh','9000000083','rashmi.singh@gmail.com','Patna'),
('Alka Yadav','9000000084','alka.yadav@gmail.com','Kanpur'),
('Neelam Gupta','9000000085','neelam.gupta@gmail.com','Agra'),
('Seema Jain','9000000086','seema.jain@gmail.com','Indore'),
('Anju Bansal','9000000087','anju.bansal@gmail.com','Bhopal'),
('Kavita Mishra','9000000088','kavita.mishra@gmail.com','Varanasi'),
('Reena Saxena','9000000089','reena.saxena@gmail.com','Meerut'),
('Payal Srivastava','9000000090','payal.srivastava@gmail.com','Noida'),

('Swati Gupta','9000000091','swati.gupta@gmail.com','Delhi'),
('Monika Sharma','9000000092','monika.sharma@gmail.com','Jaipur'),
('Tina Kapoor','9000000093','tina.kapoor@gmail.com','Chandigarh'),
('Richa Verma','9000000094','richa.verma@gmail.com','Lucknow'),
('Sonia Arora','9000000095','sonia.arora@gmail.com','Amritsar'),
('Pallavi Singh','9000000096','pallavi.singh@gmail.com','Patna'),
('Divya Mehta','9000000097','divya.mehta@gmail.com','Ahmedabad'),
('Komal Jain','9000000098','komal.jain@gmail.com','Udaipur'),
('Sakshi Sharma','9000000099','sakshi.sharma@gmail.com','Delhi'),
('Preeti Yadav','9000000100','preeti.yadav@gmail.com','Kanpur'),
('Rahul Khurana','9000000101','rahul.khurana@gmail.com','Delhi'),
('Amit Batra','9000000102','amit.batra@gmail.com','Gurgaon'),
('Karan Malhotra','9000000103','karan.malhotra@gmail.com','Delhi'),
('Rohit Arora','9000000104','rohit.arora@gmail.com','Ludhiana'),
('Sandeep Verma','9000000105','sandeep.verma@gmail.com','Lucknow'),
('Naveen Yadav','9000000106','naveen.yadav@gmail.com','Kanpur'),
('Ankur Jain','9000000107','ankur.jain@gmail.com','Indore'),
('Tarun Gupta','9000000108','tarun.gupta@gmail.com','Jaipur'),
('Varun Sharma','9000000109','varun.sharma@gmail.com','Delhi'),
('Gaurav Bansal','9000000110','gaurav.bansal@gmail.com','Bhopal'),

('Himanshu Tiwari','9000000111','himanshu.tiwari@gmail.com','Varanasi'),
('Abhishek Singh','9000000112','abhishek.singh@gmail.com','Patna'),
('Sachin Mishra','9000000113','sachin.mishra@gmail.com','Allahabad'),
('Prashant Saxena','9000000114','prashant.saxena@gmail.com','Meerut'),
('Vikas Sharma','9000000115','vikas.sharma@gmail.com','Delhi'),
('Rohit Gupta','9000000116','rohit.gupta@gmail.com','Noida'),
('Manish Yadav','9000000117','manish.yadav@gmail.com','Kanpur'),
('Deepak Sharma','9000000118','deepak.sharma@gmail.com','Jaipur'),
('Sunil Kumar','9000000119','sunil.kumar@gmail.com','Delhi'),
('Anil Verma','9000000120','anil.verma@gmail.com','Lucknow'),

('Aarti Sharma','9000000121','aarti.sharma@gmail.com','Delhi'),
('Neetu Singh','9000000122','neetu.singh@gmail.com','Patna'),
('Shalini Gupta','9000000123','shalini.gupta@gmail.com','Jaipur'),
('Kavita Verma','9000000124','kavita.verma@gmail.com','Lucknow'),
('Pooja Yadav','9000000125','pooja.yadav@gmail.com','Kanpur'),
('Meena Sharma','9000000126','meena.sharma@gmail.com','Delhi'),
('Anjali Singh','9000000127','anjali.singh@gmail.com','Patna'),
('Ritu Gupta','9000000128','ritu.gupta@gmail.com','Jaipur'),
('Neha Sharma','9000000129','neha.sharma@gmail.com','Delhi'),
('Priyanka Verma','9000000130','priyanka.verma@gmail.com','Lucknow'),

('Sakshi Gupta','9000000131','sakshi.gupta@gmail.com','Delhi'),
('Riya Singh','9000000132','riya.singh@gmail.com','Patna'),
('Anita Sharma','9000000133','anita.sharma@gmail.com','Delhi'),
('Poonam Verma','9000000134','poonam.verma@gmail.com','Lucknow'),
('Sunita Gupta','9000000135','sunita.gupta@gmail.com','Jaipur'),
('Kiran Sharma','9000000136','kiran.sharma@gmail.com','Delhi'),
('Rekha Singh','9000000137','rekha.singh@gmail.com','Patna'),
('Seema Verma','9000000138','seema.verma@gmail.com','Lucknow'),
('Alka Gupta','9000000139','alka.gupta@gmail.com','Jaipur'),
('Nisha Sharma','9000000140','nisha.sharma@gmail.com','Delhi'),

('Divya Singh','9000000141','divya.singh@gmail.com','Patna'),
('Pallavi Verma','9000000142','pallavi.verma@gmail.com','Lucknow'),
('Ruchi Gupta','9000000143','ruchi.gupta@gmail.com','Jaipur'),
('Neelam Sharma','9000000144','neelam.sharma@gmail.com','Delhi'),
('Komal Singh','9000000145','komal.singh@gmail.com','Patna'),
('Sonia Verma','9000000146','sonia.verma@gmail.com','Lucknow'),
('Rashmi Gupta','9000000147','rashmi.gupta@gmail.com','Jaipur'),
('Anu Sharma','9000000148','anu.sharma@gmail.com','Delhi'),
('Megha Singh','9000000149','megha.singh@gmail.com','Patna'),
('Ritu Verma','9000000150','ritu.verma@gmail.com','Lucknow');


-- Wholesale Customers
INSERT INTO wholesale_customer (business_name, contact_person, phone, email, address, discount_percent) VALUES
('Tech Solutions Pvt Ltd', 'Arjun Mehta', '9000011111', 'techsolutions@gmail.com', 'Bangalore', 10),
('Future Computers', 'Karan Sharma', '9000022222', 'future@gmail.com', 'Hyderabad', 15),
('Global IT Hub', 'Rohit Verma', '9000033333', 'globalit@gmail.com', 'Delhi', 12),
('NextGen Technologies', 'Amit Patel', '9000044444', 'nextgen@gmail.com', 'Ahmedabad', 18),
('Prime Digital Systems', 'Vikas Singh', '9000055555', 'prime@gmail.com', 'Lucknow', 10),
('Smart Tech Distributors', 'Suresh Reddy', '9000066666', 'smarttech@gmail.com', 'Chennai', 20),
('Infinity IT Solutions', 'Rahul Gupta', '9000077777', 'infinity@gmail.com', 'Pune', 15),
('Apex Computer World', 'Nikhil Jain', '9000088888', 'apex@gmail.com', 'Indore', 12),
('Elite Techno Services', 'Manish Yadav', '9000099999', 'elite@gmail.com', 'Kanpur', 17),
('Digital Planet Pvt Ltd', 'Deepak Mishra', '9000100000', 'digitalplanet@gmail.com', 'Patna', 14),

('Vertex IT Solutions', 'Tarun Bansal', '9000100001', 'vertex@gmail.com', 'Jaipur', 11),
('BlueSky Technologies', 'Ankit Saxena', '9000100002', 'bluesky@gmail.com', 'Noida', 16),
('Mega Byte Systems', 'Gaurav Arora', '9000100003', 'megabyte@gmail.com', 'Chandigarh', 13),
('Skyline IT Hub', 'Harsh Agarwal', '9000100004', 'skyline@gmail.com', 'Bhopal', 19),
('Sunrise Digital', 'Pankaj Tiwari', '9000100005', 'sunrise@gmail.com', 'Varanasi', 10),
('Urban Tech World', 'Ravi Chauhan', '9000100006', 'urbantech@gmail.com', 'Dehradun', 18),
('Galaxy IT Traders', 'Kunal Shah', '9000100007', 'galaxy@gmail.com', 'Surat', 15),
('OmniTech Solutions', 'Ashish Srivastava', '9000100008', 'omnitech@gmail.com', 'Nagpur', 12),
('National Computer House', 'Rajesh Kumar', '9000100009', 'national@gmail.com', 'Kolkata', 20),
('Rapid Tech Services', 'Vivek Anand', '9000100010', 'rapidtech@gmail.com', 'Mumbai', 14),

('Secure IT Systems', 'Sanjay Khanna', '9000100011', 'secureit@gmail.com', 'Delhi', 16),
('Innovative Computers', 'Mohit Saini', '9000100012', 'innovative@gmail.com', 'Gurgaon', 13),
('CoreTech Pvt Ltd', 'Abhishek Roy', '9000100013', 'coretech@gmail.com', 'Kolkata', 17),
('Digital Edge Solutions', 'Yash Thakur', '9000100014', 'digitaledge@gmail.com', 'Shimla', 11),
('Proxima Technologies', 'Aditya Desai', '9000100015', 'proxima@gmail.com', 'Rajkot', 18),

('Zenith IT Services', 'Rakesh Malhotra', '9000100016', 'zenith@gmail.com', 'Delhi', 12),
('Matrix Computers', 'Sandeep Verma', '9000100017', 'matrix@gmail.com', 'Lucknow', 15),
('Alpha Tech Systems', 'Naveen Yadav', '9000100018', 'alpha@gmail.com', 'Kanpur', 14),
('Delta IT Hub', 'Ankur Jain', '9000100019', 'delta@gmail.com', 'Indore', 16),
('Sigma Solutions', 'Tarun Gupta', '9000100020', 'sigma@gmail.com', 'Jaipur', 13),

('Orbit Technologies', 'Varun Sharma', '9000100021', 'orbit@gmail.com', 'Delhi', 19),
('Nimbus IT World', 'Gaurav Bansal', '9000100022', 'nimbus@gmail.com', 'Bhopal', 11),
('Pioneer Systems', 'Himanshu Tiwari', '9000100023', 'pioneer@gmail.com', 'Varanasi', 18),
('Fusion Tech Pvt Ltd', 'Abhishek Singh', '9000100024', 'fusion@gmail.com', 'Patna', 17),
('Core Digital Hub', 'Sachin Mishra', '9000100025', 'coredigital@gmail.com', 'Prayagraj', 14),

('Nova IT Solutions', 'Prashant Saxena', '9000100026', 'nova@gmail.com', 'Meerut', 15),
('Binary Systems', 'Vikas Sharma', '9000100027', 'binary@gmail.com', 'Delhi', 12),
('Quantum Technologies', 'Rohit Gupta', '9000100028', 'quantum@gmail.com', 'Noida', 20),
('Logic IT Services', 'Manish Yadav', '9000100029', 'logic@gmail.com', 'Kanpur', 13),
('TechBridge Pvt Ltd', 'Deepak Sharma', '9000100030', 'techbridge@gmail.com', 'Jaipur', 16);

-- Online Sales
INSERT INTO online_sales (retail_id, product_id, quantity, sale_date, payment_method) VALUES
(1, 1, 1, '2026-02-01', 'UPI'),
(2, 2, 2, '2026-02-02', 'Credit Card'),
(3, 3, 1, '2026-02-03', 'Net Banking');

-- Offline Sales
INSERT INTO offline_sales (wholesale_id, product_id, quantity, sale_date, payment_method) VALUES
(1, 1, 5, '2026-02-04', 'Cash'),
(2, 2, 3, '2026-02-05', 'Bank Transfer');

-- Retail Bill
INSERT INTO retail_bill (online_sale_id, total_amount, gst) VALUES
(1, 64900.00, 9900.00),
(2, 1888.00, 288.00),
(3, 1416.00, 216.00);

-- Wholesale Bill
INSERT INTO wholesale_bill (offline_sale_id, discount, gst, total_amount) VALUES
(1, 27500.00, 44550.00, 292050.00),
(2, 6750.00, 6075.00, 39825.00);

-- Final check
SELECT * FROM customer;
SELECT * FROM product;
SELECT * FROM sales;
select * from retail_customer;
select * from online_sales;
select * from offline_sales;

select * from retail_bill;
DELIMITER $$

CREATE PROCEDURE generate_bill(IN sid INT)
BEGIN
    INSERT INTO bill
    SELECT 
        s.sale_id,
        s.sale_id,
        c.name,
        c.customer_type,
        p.product_name,
        s.quantity,
        p.price,
        (p.price * s.quantity * 0.18),
        (p.price * s.quantity * 1.18),
        s.sale_mode,
        s.sale_date
    FROM sales s
    JOIN customer c ON s.customer_id = c.customer_id
    JOIN product p ON s.product_id = p.product_id
    WHERE s.sale_id = sid;
END$$

DELIMITER ;


SELECT * FROM bill;

DROP TABLE bill;

CREATE TABLE bill (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    sale_id INT,
    customer_name VARCHAR(50),
    customer_type VARCHAR(20),
    product_name VARCHAR(100),
    quantity INT,
    price INT,
    gst DECIMAL(10,2),
    total_amount DECIMAL(10,2),
    sale_mode VARCHAR(20),
    bill_date DATE,
    FOREIGN KEY (sale_id) REFERENCES sales(sale_id)
);

select* from bill;

SHOW TABLES;

SELECT * FROM customer;
SELECT * FROM supplier;
SELECT * FROM product;
SELECT * FROM purchase;
SELECT * FROM sales;
SELECT * FROM stock;
SELECT * FROM bill;
select * from online_sales;

DELIMITER $$

CREATE TRIGGER update_stock_after_sale
AFTER INSERT ON sales
FOR EACH ROW
BEGIN
    UPDATE stock
    SET available_qty = available_qty - NEW.quantity
    WHERE product_id = NEW.product_id;
END$$

