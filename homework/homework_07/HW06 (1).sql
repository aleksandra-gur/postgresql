```sql
-- ============================================
-- HW06. Автоматический перенос данных в 1НФ
-- PostgreSQL
-- ============================================

-- ЭТАП 1. Создание схемы и таблиц

CREATE SCHEMA IF NOT EXISTS hw06;
SET search_path TO hw06;

DROP TABLE IF EXISTS delivery_lines_1nf;
DROP TABLE IF EXISTS raw_deliveries;

CREATE TABLE raw_deliveries (
    delivery_id INTEGER PRIMARY KEY,
    delivery_date DATE,
    supplier_id INTEGER,
    supplier_name VARCHAR(100),
    supplier_phone VARCHAR(20),
    items TEXT
);

CREATE TABLE delivery_lines_1nf (
    delivery_id INTEGER,
    delivery_date DATE,
    supplier_id INTEGER,
    supplier_name VARCHAR(100),
    supplier_phone VARCHAR(20),
    product_id INTEGER,
    product_title VARCHAR(100),
    quantity INTEGER,
    unit_price NUMERIC(10, 2),
    PRIMARY KEY (delivery_id, product_id)
);


-- ЭТАП 2. Добавление исходных данных

INSERT INTO raw_deliveries
(delivery_id, delivery_date, supplier_id, supplier_name, supplier_phone, items)
VALUES
(5001, '2026-12-01', 1, 'Север', '111-111',
 '201 | Тетрадь | 10 | 45.50; 202 | Ручка | 20 | 30.00'),

(5002, '2026-12-02', 2, 'Вектор', '222-222',
 '201 | Тетрадь | 5 | 44.00; 203 | Папка | 8 | 120.00'),

(5003, '2026-12-03', 1, 'Север', '111-111',
 '202 | Ручка | 12 | 29.50');


-- ЭТАП 3. Просмотр исходных данных

SELECT *
FROM raw_deliveries
ORDER BY delivery_id;


-- ЭТАП 4. Автоматический перенос данных в 1НФ

INSERT INTO delivery_lines_1nf (
    delivery_id,
    delivery_date,
    supplier_id,
    supplier_name,
    supplier_phone,
    product_id,
    product_title,
    quantity,
    unit_price
)
SELECT
    r.delivery_id,
    r.delivery_date,
    r.supplier_id,
    r.supplier_name,
    r.supplier_phone,
    TRIM(split_part(p.item, '|', 1))::INTEGER,
    TRIM(split_part(p.item, '|', 2)),
    TRIM(split_part(p.item, '|', 3))::INTEGER,
    TRIM(split_part(p.item, '|', 4))::NUMERIC(10, 2)
FROM raw_deliveries AS r
CROSS JOIN LATERAL string_to_table(r.items, ';') AS p(item);


-- ЭТАП 5. Проверка результата переноса

SELECT
    delivery_id,
    product_id,
    product_title,
    quantity,
    unit_price
FROM delivery_lines_1nf
ORDER BY delivery_id, product_id;


-- ЭТАП 6. Поиск товара с идентификатором 201

SELECT
    delivery_id,
    product_id,
    product_title,
    quantity,
    unit_price
FROM delivery_lines_1nf
WHERE product_id = 201
ORDER BY delivery_id;


-- ЭТАП 7. Ответы на вопросы задания

/*
1. Одна строка таблицы delivery_lines_1nf описывает
один товар в одной поставке.

2. Составной первичный ключ — (delivery_id, product_id),
поскольку одна поставка содержит несколько товаров,
а один товар может встречаться в разных поставках.

3. Функция string_to_table(r.items, ';')
разделяет список товаров на отдельные строки.
*/


-- ЭТАП 8. Вывод по проекту

/*
Если в проекте учёта книг в библиотеке одна операция
выдачи может включать несколько книг, список книг
необходимо хранить отдельными строками в связующей
таблице, например loan_books.

Каждая строка такой таблицы будет соответствовать
одной книге в одной операции выдачи.
*/