USE magnum;

CREATE TABLE IF NOT EXISTS price_stats (
    stat_id    INT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(50),
    avg_value  DECIMAL(12,2),
    sum_value  DECIMAL(14,2),
    max_value  DECIMAL(12,2),
    min_value  DECIMAL(12,2),
    row_count  INT,
    calc_date  DATETIME
);

DELIMITER $$

CREATE PROCEDURE pr_price_stats()
BEGIN
    DECLARE v_avg DECIMAL(12,2); DECLARE v_sum DECIMAL(14,2);
    DECLARE v_max DECIMAL(12,2); DECLARE v_min DECIMAL(12,2); DECLARE v_cnt INT;
    SELECT AVG(price), SUM(price), MAX(price), MIN(price), COUNT(*)
      INTO v_avg, v_sum, v_max, v_min, v_cnt
      FROM dishes;
    INSERT INTO price_stats (table_name, avg_value, sum_value, max_value, min_value, row_count, calc_date)
    VALUES ('dishes', v_avg, v_sum, v_max, v_min, v_cnt, NOW());
END$$

CREATE PROCEDURE pr_close_order(IN p_order_id INT)
BEGIN
    UPDATE orders SET status = 'Закрыт', close_date = CURDATE()
    WHERE order_id = p_order_id;
END$$

CREATE PROCEDURE pr_add_item(IN p_order_id INT, IN p_dish_id INT, IN p_qty DECIMAL(6,2))
BEGIN
    DECLARE v_no INT;
    SELECT IFNULL(MAX(item_no),0) + 1 INTO v_no
      FROM order_items WHERE order_id = p_order_id;
    INSERT INTO order_items (order_id, item_no, dish_id, quantity, note)
    VALUES (p_order_id, v_no, p_dish_id, p_qty, NULL);
END$$

CREATE FUNCTION fn_count_by_status(p_status VARCHAR(10)) RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE v_cnt INT;
    SELECT COUNT(*) INTO v_cnt FROM orders WHERE status = p_status;
    RETURN v_cnt;
END$$

CREATE FUNCTION fn_order_total(p_order_id INT) RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    DECLARE v_total DECIMAL(12,2);
    SELECT IFNULL(SUM(oi.quantity * d.price), 0) INTO v_total
      FROM order_items oi JOIN dishes d ON oi.dish_id = d.dish_id
     WHERE oi.order_id = p_order_id;
    RETURN v_total;
END$$

CREATE FUNCTION fn_avg_check(p_emp_id INT) RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    DECLARE v_avg DECIMAL(12,2);
    SELECT IFNULL(SUM(oi.quantity*d.price) / COUNT(DISTINCT o.order_id), 0) INTO v_avg
      FROM orders o JOIN order_items oi ON o.order_id = oi.order_id
                    JOIN dishes d       ON oi.dish_id = d.dish_id
     WHERE o.employee_id = p_emp_id;
    RETURN v_avg;
END$$

CREATE TRIGGER trg_oi_after_insert
AFTER INSERT ON order_items FOR EACH ROW
BEGIN
    UPDATE dishes SET sold_qty = sold_qty + NEW.quantity WHERE dish_id = NEW.dish_id;
END$$

CREATE TRIGGER trg_oi_after_delete
AFTER DELETE ON order_items FOR EACH ROW
BEGIN
    UPDATE dishes SET sold_qty = sold_qty - OLD.quantity WHERE dish_id = OLD.dish_id;
END$$

CREATE TRIGGER trg_oi_after_update
AFTER UPDATE ON order_items FOR EACH ROW
BEGIN
    UPDATE dishes SET sold_qty = sold_qty - OLD.quantity WHERE dish_id = OLD.dish_id;
    UPDATE dishes SET sold_qty = sold_qty + NEW.quantity WHERE dish_id = NEW.dish_id;
END$$

CREATE PROCEDURE pr_backup_clients()
BEGIN
    DECLARE v_id INT; DECLARE v_name VARCHAR(100);
    DECLARE v_phone VARCHAR(20); DECLARE v_email VARCHAR(100);
    DECLARE v_done INT DEFAULT 0;
    DECLARE cur CURSOR FOR SELECT client_id, full_name, phone, email FROM clients;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    CREATE TABLE IF NOT EXISTS clients_backup LIKE clients;
    TRUNCATE TABLE clients_backup;
    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_id, v_name, v_phone, v_email;
        IF v_done = 1 THEN LEAVE read_loop; END IF;
        INSERT INTO clients_backup (client_id, full_name, phone, email)
        VALUES (v_id, v_name, v_phone, v_email);
    END LOOP;
    CLOSE cur;
END$$

CREATE PROCEDURE pr_category_report()
BEGIN
    DECLARE v_id INT; DECLARE v_name VARCHAR(50);
    DECLARE v_cnt INT; DECLARE v_avg DECIMAL(10,2);
    DECLARE v_done INT DEFAULT 0;
    DECLARE cur CURSOR FOR SELECT category_id, category_name FROM categories;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    CREATE TABLE IF NOT EXISTS category_report (
        category_id   INT PRIMARY KEY,
        category_name VARCHAR(50),
        dish_cnt      INT,
        avg_price     DECIMAL(10,2)
    );
    TRUNCATE TABLE category_report;
    OPEN cur;
    rep_loop: LOOP
        FETCH cur INTO v_id, v_name;
        IF v_done = 1 THEN LEAVE rep_loop; END IF;
        SELECT COUNT(*), IFNULL(AVG(price),0) INTO v_cnt, v_avg
          FROM dishes WHERE category_id = v_id;
        INSERT INTO category_report (category_id, category_name, dish_cnt, avg_price)
        VALUES (v_id, v_name, v_cnt, v_avg);
    END LOOP;
    CLOSE cur;
END$$

CREATE PROCEDURE pr_archive_closed_orders()
BEGIN
    DECLARE v_id INT; DECLARE v_client INT; DECLARE v_table INT;
    DECLARE v_emp INT; DECLARE v_date DATE; DECLARE v_status VARCHAR(10); DECLARE v_close DATE;
    DECLARE v_done INT DEFAULT 0;
    DECLARE cur CURSOR FOR
        SELECT order_id, client_id, table_id, employee_id, order_date, status, close_date
          FROM orders WHERE status = 'Закрыт';
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    CREATE TABLE IF NOT EXISTS orders_archive LIKE orders;
    TRUNCATE TABLE orders_archive;
    OPEN cur;
    arch_loop: LOOP
        FETCH cur INTO v_id, v_client, v_table, v_emp, v_date, v_status, v_close;
        IF v_done = 1 THEN LEAVE arch_loop; END IF;
        INSERT INTO orders_archive VALUES (v_id, v_client, v_table, v_emp, v_date, v_status, v_close);
    END LOOP;
    CLOSE cur;
END$$

DELIMITER ;

UPDATE dishes d SET sold_qty = (SELECT IFNULL(SUM(oi.quantity),0)
                                FROM order_items oi WHERE oi.dish_id = d.dish_id);
CALL pr_price_stats();
SELECT * FROM price_stats;
CALL pr_close_order(4);
SELECT * FROM orders WHERE order_id = 4;
CALL pr_add_item(6, 10, 1);
DELETE FROM order_items WHERE order_id = 6 AND item_no = 2;
SELECT dish_id, dish_name, sold_qty FROM dishes ORDER BY dish_id;
SELECT fn_count_by_status('Закрыт') AS closed_orders;
SELECT fn_order_total(1) AS total_order_1;
SELECT fn_avg_check(1) AS avg_check_waiter_1;
CALL pr_backup_clients();
SELECT * FROM clients_backup;
CALL pr_category_report();
SELECT * FROM category_report;
CALL pr_archive_closed_orders();
SELECT * FROM orders_archive;