DROP DATABASE IF EXISTS magnum;
CREATE DATABASE magnum CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE magnum;

CREATE TABLE categories (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50)  NOT NULL UNIQUE,
    description   VARCHAR(200) NULL
);

CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    last_name   VARCHAR(50) NOT NULL,
    first_name  VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50) NULL,
    job_title   VARCHAR(50) NOT NULL,
    phone       VARCHAR(20) NULL
);

CREATE TABLE clients (
    client_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone     VARCHAR(20)  NOT NULL,
    email     VARCHAR(100) NULL
);

CREATE TABLE dining_tables (
    table_id     INT AUTO_INCREMENT PRIMARY KEY,
    table_number INT NOT NULL UNIQUE,
    seats_count  INT NOT NULL,
    hall         VARCHAR(20) NOT NULL
);

CREATE TABLE dishes (
    dish_id     INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    dish_name   VARCHAR(100) NOT NULL,
    price       DECIMAL(10,2) NOT NULL,
    description VARCHAR(255) NULL,
    CONSTRAINT fk_dishes_cat FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE orders (
    order_id    INT AUTO_INCREMENT PRIMARY KEY,
    client_id   INT NOT NULL,
    table_id    INT NOT NULL,
    employee_id INT NOT NULL,
    order_date  DATE NOT NULL,
    status      VARCHAR(10) NOT NULL DEFAULT 'Новый'
                CHECK (status IN ('Новый','В работе','Закрыт')),
    CONSTRAINT fk_orders_client FOREIGN KEY (client_id)
        REFERENCES clients(client_id)      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_orders_table  FOREIGN KEY (table_id)
        REFERENCES dining_tables(table_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_orders_emp    FOREIGN KEY (employee_id)
        REFERENCES employees(employee_id)  ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE order_items (
    order_id INT NOT NULL,
    item_no  INT NOT NULL,
    dish_id  INT NOT NULL,
    quantity DECIMAL(6,2) NOT NULL,
    note     VARCHAR(100) NULL,
    PRIMARY KEY (order_id, item_no),
    CONSTRAINT fk_oi_order FOREIGN KEY (order_id)
        REFERENCES orders(order_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_oi_dish  FOREIGN KEY (dish_id)
        REFERENCES dishes(dish_id)  ON UPDATE CASCADE ON DELETE RESTRICT
);

ALTER TABLE orders  ADD COLUMN close_date DATE NULL;
ALTER TABLE dishes  ADD COLUMN sold_qty DECIMAL(8,2) NOT NULL DEFAULT 0;
ALTER TABLE clients ADD COLUMN discount_percent DECIMAL(5,2) NOT NULL DEFAULT 0.00;
ALTER TABLE clients MODIFY COLUMN discount_percent DECIMAL(6,2) NOT NULL DEFAULT 0.00;

INSERT INTO categories (category_id, category_name, description) VALUES
 (1,'Закуски','Холодные и горячие закуски'),
 (2,'Салаты','Свежие и тёплые салаты'),
 (3,'Супы','Горячие супы'),
 (4,'Основные блюда','Мясные, рыбные и вегетарианские блюда'),
 (5,'Десерты','Сладкие блюда и выпечка'),
 (6,'Напитки','Алкогольные и безалкогольные напитки');

INSERT INTO employees (employee_id, last_name, first_name, middle_name, job_title, phone) VALUES
 (1,'Смирнов','Алексей','Иванович','Официант','+7-495-100-20-01'),
 (2,'Козлова','Мария','Петровна','Бармен','+7-495-100-20-02'),
 (3,'Иванов','Дмитрий','Сергеевич','Шеф-повар','+7-495-100-20-03'),
 (4,'Петрова','Анна','Владимировна','Официант','+7-495-100-20-04'),
 (5,'Соколов','Игорь','Андреевич','Администратор','+7-495-100-20-05'),
 (6,'Морозова','Елена','Николаевна','Официант','+7-495-100-20-06');

INSERT INTO clients (client_id, full_name, phone, email) VALUES
 (1,'Орлов Павел Викторович','+7-916-111-22-01','orlov@example.com'),
 (2,'Кузнецова Марина Дмитриевна','+7-916-111-22-02',NULL),
 (3,'Лебедев Сергей Александрович','+7-916-111-22-03','lebedev@example.com'),
 (4,'Новикова Екатерина Сергеевна','+7-916-111-22-04','novikova@example.com'),
 (5,'Волков Андрей Петрович','+7-916-111-22-05',NULL),
 (6,'Сидорова Ольга Ивановна','+7-916-111-22-06','sidorova@example.com'),
 (7,'Ковалёв М.Ю.','+7-916-111-22-07','kovalev@example.com');

INSERT INTO dining_tables (table_id, table_number, seats_count, hall) VALUES
 (1,1,2,'Основной'),(2,2,4,'Основной'),(3,3,4,'Основной'),
 (4,4,6,'VIP'),(5,5,8,'VIP'),(6,6,4,'Терраса');

INSERT INTO dishes (dish_id, category_id, dish_name, price, description) VALUES
 (1,1,'Брускетта с томатами и базиликом',390.00,'Подсушенный хлеб, свежие томаты, базилик, оливковое масло'),
 (2,1,'Начос с сыром и сальсой',450.00,'Кукурузные чипсы, сырный соус, острая сальса'),
 (3,2,'Классический салат Цезарь',520.00,'Ромен, куриное филе, пармезан, гренки, соус цезарь'),
 (4,2,'Греческий салат с фетой',480.00,'Томаты, огурцы, перец, маслины, сыр фета'),
 (5,3,'Французский луковый суп',420.00,'Луковый бульон, гренки, запечённый сыр'),
 (6,3,'Томатный суп-пюре',390.00,'Крем-суп из томатов с базиликом'),
 (7,4,'Говядина Веллингтон',1450.00,'Говяжья вырезка в слоёном тесте с грибным дюксельсом'),
 (8,4,'Пирог с бараниной и картофельным пюре',890.00,'Запечённый пирог с бараниной, картофельное пюре'),
 (9,4,'Рыба с чипсами',760.00,'Треска в кляре, картофель фри, соус тартар'),
 (10,5,'Чизкейк Нью-Йорк',410.00,'Классический сливочный чизкейк'),
 (11,5,'Пудинг с карамельным соусом',380.00,'Тёплый пудинг, карамельный соус'),
 (12,6,'Домашний лимонад',290.00,'Лимон, мята, содовая'),
 (13,6,'Эспрессо',180.00,'Классический эспрессо'),
 (14,6,'Джин-тоник',520.00,'Джин, тоник, лайм, лёд'),
 (15,6,'Крафтовое пиво 0,5 л',450.00,'Светлое нефильтрованное пиво, разливное');

INSERT INTO orders (order_id, client_id, table_id, employee_id, order_date, status, close_date) VALUES
 (1,1,2,1,'2026-11-02','Закрыт','2026-11-02'),
 (2,2,4,4,'2026-11-03','Закрыт','2026-11-03'),
 (3,3,5,6,'2026-11-05','Закрыт','2026-11-05'),
 (4,4,1,1,'2026-11-06','В работе',NULL),
 (5,6,6,4,'2026-11-07','В работе',NULL),
 (6,7,3,6,'2026-11-07','Новый',NULL);

INSERT INTO order_items (order_id, item_no, dish_id, quantity, note) VALUES
 (1,1,3,2,NULL),(1,2,7,1,'Прожарка medium'),(1,3,14,2,NULL),
 (2,1,2,1,NULL),(2,2,9,3,'Соус отдельно'),(2,3,15,3,NULL),
 (3,1,5,4,NULL),(3,2,8,4,'Без лука'),(3,3,10,4,NULL),
 (4,1,1,2,NULL),(4,2,12,2,'Без сахара'),
 (5,1,4,2,NULL),(5,2,13,2,NULL),
 (6,1,6,1,NULL);

UPDATE orders SET status='Закрыт', close_date='2026-11-08' WHERE order_id=5;
UPDATE clients SET email='kuznetsova@example.com' WHERE client_id=2;

DELETE FROM clients WHERE client_id=5;
INSERT INTO clients (client_id, full_name, phone, email)
VALUES (5,'Волков Андрей Петрович','+7-916-111-22-05',NULL);

CREATE USER IF NOT EXISTS 'waiter'@'localhost'   IDENTIFIED BY 'waiter123';
CREATE USER IF NOT EXISTS 'kitchen'@'localhost'  IDENTIFIED BY 'kitchen123';
CREATE USER IF NOT EXISTS 'manager'@'localhost'  IDENTIFIED BY 'manager123';
CREATE USER IF NOT EXISTS 'director'@'localhost' IDENTIFIED BY 'director123';

GRANT SELECT, INSERT, UPDATE ON magnum.orders      TO 'waiter'@'localhost';
GRANT SELECT, INSERT, UPDATE ON magnum.order_items TO 'waiter'@'localhost';
GRANT SELECT, INSERT, UPDATE ON magnum.clients     TO 'waiter'@'localhost';
GRANT SELECT ON magnum.dishes        TO 'waiter'@'localhost';
GRANT SELECT ON magnum.dining_tables TO 'waiter'@'localhost';
GRANT SELECT ON magnum.orders      TO 'kitchen'@'localhost';
GRANT SELECT ON magnum.order_items TO 'kitchen'@'localhost';
GRANT SELECT ON magnum.dishes      TO 'kitchen'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON magnum.* TO 'manager'@'localhost';
GRANT SELECT ON magnum.* TO 'director'@'localhost';
FLUSH PRIVILEGES;
SHOW GRANTS FOR 'waiter'@'localhost';

DESCRIBE categories;
DESCRIBE employees;
DESCRIBE clients;
DESCRIBE dining_tables;
DESCRIBE dishes;
DESCRIBE orders;
DESCRIBE order_items;