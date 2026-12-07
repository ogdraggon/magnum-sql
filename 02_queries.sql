USE magnum;

SELECT o.order_id, c.full_name, t.table_number, t.hall, o.order_date
FROM orders o, clients c, dining_tables t
WHERE o.client_id = c.client_id
  AND o.table_id  = t.table_id
  AND o.status = 'Закрыт'
ORDER BY o.order_date DESC, o.order_id;

SELECT o.order_id, d.dish_name, cat.category_name,
       oi.quantity, d.price,
       oi.quantity * d.price AS summa_position
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN dishes d       ON oi.dish_id = d.dish_id
JOIN categories cat ON d.category_id = cat.category_id
ORDER BY o.order_id, oi.item_no;

SELECT COUNT(*)                   AS total_positions,
       SUM(oi.quantity * d.price) AS revenue,
       AVG(oi.quantity * d.price) AS avg_position,
       MAX(oi.quantity * d.price) AS max_position,
       MIN(oi.quantity * d.price) AS min_position
FROM order_items oi JOIN dishes d ON oi.dish_id = d.dish_id;

SELECT cat.category_name,
       SUM(oi.quantity)           AS sold_qty,
       SUM(oi.quantity * d.price) AS revenue
FROM order_items oi
JOIN dishes d       ON oi.dish_id = d.dish_id
JOIN categories cat ON d.category_id = cat.category_id
GROUP BY cat.category_id, cat.category_name
HAVING SUM(oi.quantity * d.price) > 2000
ORDER BY revenue DESC;

SELECT e.last_name, e.first_name, COUNT(o.order_id) AS orders_cnt
FROM orders o JOIN employees e ON o.employee_id = e.employee_id
GROUP BY e.employee_id, e.last_name, e.first_name
HAVING COUNT(o.order_id) >= 2;

SELECT order_id, order_date, status
FROM orders
WHERE order_id IN (SELECT oi.order_id
                   FROM order_items oi JOIN dishes d ON oi.dish_id = d.dish_id
                   WHERE d.category_id = 2);

SELECT dish_name, price
FROM dishes
WHERE price > ALL (SELECT price FROM dishes WHERE category_id = 6);

SELECT o.order_id, o.status,
       IF(o.status = 'Закрыт', 'Оплачен', 'Не оплачен')    AS payment,
       IF(t.hall = 'VIP', 'VIP-обслуживание', 'Общий зал') AS service_type,
       IFNULL(o.close_date, 'ещё открыт')                  AS close_info
FROM orders o JOIN dining_tables t ON o.table_id = t.table_id;

CREATE VIEW v_dish_popularity AS
SELECT d.dish_name, cat.category_name,
       SUM(oi.quantity)           AS sold_qty,
       SUM(oi.quantity * d.price) AS revenue
FROM order_items oi
JOIN dishes d       ON oi.dish_id = d.dish_id
JOIN categories cat ON d.category_id = cat.category_id
GROUP BY d.dish_id, d.dish_name, cat.category_name;

SELECT * FROM v_dish_popularity ORDER BY sold_qty DESC;

WITH order_sums AS (
    SELECT o.order_id, o.employee_id, SUM(oi.quantity * d.price) AS total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN dishes d       ON oi.dish_id = d.dish_id
    GROUP BY o.order_id, o.employee_id
)
SELECT e.last_name, e.first_name,
       COUNT(os.order_id) AS orders_cnt,
       SUM(os.total)      AS revenue,
       AVG(os.total)      AS avg_check
FROM order_sums os JOIN employees e ON os.employee_id = e.employee_id
GROUP BY e.employee_id, e.last_name, e.first_name
ORDER BY revenue DESC;

EXPLAIN SELECT * FROM orders WHERE status = 'В работе';
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_dishes_price  ON dishes(price);
EXPLAIN SELECT * FROM orders WHERE status = 'В работе';

START TRANSACTION;
UPDATE orders SET status = 'В работе' WHERE order_id = 6 AND status = 'Новый';
INSERT INTO order_items (order_id, item_no, dish_id, quantity, note)
VALUES (6, 2, 13, 1, NULL);
COMMIT;

START TRANSACTION;
DELETE FROM order_items WHERE order_id = 6;
SELECT COUNT(*) AS positions_after_delete FROM order_items WHERE order_id = 6;
ROLLBACK;
SELECT COUNT(*) AS positions_restored FROM order_items WHERE order_id = 6;

SET @st = 'Закрыт';
PREPARE stmt_by_status FROM
  'SELECT order_id, order_date, status FROM orders WHERE status = ? ORDER BY order_date';
EXECUTE stmt_by_status USING @st;
DEALLOCATE PREPARE stmt_by_status;