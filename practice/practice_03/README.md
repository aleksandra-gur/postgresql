# Практика 3. DQL, агрегаты и DCL

Комплексная работа на учебной схеме `p18_practice`. Задания охватывают выборку и фильтрацию данных, агрегатные функции, объединение таблиц и управление привилегиями ролей.

## Файлы

- [03_Практика_исходник.sql](03_Практика_исходник.sql) — создание схемы, таблиц и исходных данных.
- `screen/` — скриншоты выполнения запросов, на которые ссылается отчёт.

## Блок 1. DQL — 35 баллов

### 1.1. Фильтрация товаров (7 баллов)

```sql
SELECT product_id, title, list_price
FROM p18_practice.products
WHERE category = 'Аксессуары'
  AND list_price >= 1000
  AND list_price <= 3000
ORDER BY list_price, product_id;
```
![](screen/1.png)

### 1.2. Поиск по имени и городу (7 баллов)

```sql
SELECT customer_id, name, city
FROM p18_practice.customers
WHERE city IN ('Москва', 'Санкт-Петербург')
  AND name ILIKE '%а%'
ORDER BY customer_id ASC;
```
![](screen/2.png)

### 1.3. Отсутствующие контакты (7 баллов)

```sql
SELECT customer_id, name,
       COALESCE(email, 'Не указан') AS email_display
FROM p18_practice.customers
WHERE email IS NULL
ORDER BY customer_id ASC;
```
![](screen/3.png)

### 1.4. Классификация цены (7 баллов)

```sql
SELECT product_id, title,
       CASE
           WHEN list_price >= 15000 THEN 'Дорогой'
           WHEN list_price >= 3000 THEN 'Средний'
           ELSE 'Бюджетный'
       END AS price_group
FROM p18_practice.products
ORDER BY product_id ASC;
```
![](screen/4.png)

### 1.5. Вторая страница каталога (7 баллов)

```sql
SELECT product_id, title, list_price
FROM p18_practice.products
ORDER BY list_price DESC, product_id ASC
OFFSET 2
LIMIT 2;
```
![](screen/5.png)

## Блок 2. Агрегаты — 40 баллов

### 2.1. Общая статистика заказов (8 баллов)

```sql
SELECT COUNT(*) AS order_count,
       COUNT(DISTINCT customer_id) AS customer_count,
       MIN(order_date) AS first_order,
       MAX(order_date) AS last_order
FROM p18_practice.orders;
```
![](screen/6.png)

### 2.2. Выручка по оплаченным заказам (10 баллов)

```sql
SELECT o.order_id,
       SUM(quantity * sale_price) AS revenue
FROM p18_practice.orders o
JOIN p18_practice.order_items oi ON o.order_id = oi.order_id
WHERE status = 'paid'
GROUP BY o.order_id
ORDER BY o.order_id ASC;
```
![](screen/7.png)

### 2.3. Активные покупатели (10 баллов)

```sql
SELECT c.customer_id, name, COUNT(order_id) AS paid_count
FROM p18_practice.customers c
JOIN p18_practice.orders o ON c.customer_id = o.customer_id
WHERE status = 'paid'
GROUP BY c.customer_id, name
HAVING COUNT(order_id) >= 2
ORDER BY c.customer_id ASC;
```
![](screen/8.png)

### 2.4. Товары, включая непроданные (12 баллов)

```sql
SELECT p.product_id, title,
       COALESCE(SUM(CASE WHEN status = 'paid' THEN quantity ELSE 0 END), 0) AS units_sold,
       COALESCE(SUM(CASE WHEN status = 'paid' THEN quantity * sale_price ELSE 0 END), 0) AS revenue
FROM p18_practice.products p
LEFT JOIN p18_practice.order_items oi ON p.product_id = oi.product_id
LEFT JOIN p18_practice.orders o ON oi.order_id = o.order_id
GROUP BY p.product_id, title
ORDER BY p.product_id ASC;
```
![](screen/9.png)

## Блок 3. DCL — 25 баллов

### 3.1. Роли и минимальные привилегии (10 баллов)

```sql
CREATE ROLE p18_analyst NOLOGIN;
CREATE ROLE p18_manager NOLOGIN;

REVOKE ALL ON SCHEMA p18_practice FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA p18_practice FROM PUBLIC;

GRANT USAGE ON SCHEMA p18_practice TO p18_analyst, p18_manager;
GRANT SELECT ON ALL TABLES IN SCHEMA p18_practice TO p18_analyst;
GRANT SELECT ON ALL TABLES IN SCHEMA p18_practice TO p18_manager;
GRANT INSERT, UPDATE ON p18_practice.orders, p18_practice.order_items TO p18_manager;
```
![](screen/10.png)

### 3.2. Проверка прав доступа (8 баллов)

Проверяются права чтения и изменения данных от имени ролей аналитика и менеджера. Каждая проверка обёрнута в транзакцию с последующим `ROLLBACK`, поэтому тестовые изменения не сохраняются.

![](screen/11.png)
![](screen/12.png)

### 3.3. Отзыв права (7 баллов)

После отзыва привилегии `UPDATE` проверяются доступные действия с помощью `has_table_privilege`.

![](screen/13.png)

## Сводка прав

| Роль и объект | SELECT | INSERT | UPDATE | DELETE |
|---|---|---|---|---|
| Аналитик / orders | да | нет | нет | нет |
| Менеджер / orders (до REVOKE) | да | да | да | нет |
| Менеджер / products | да | нет | нет | нет |
| Менеджер / orders (после REVOKE) | да | да | нет | нет |

## Контрольные вопросы

1. **Почему COUNT(*) и COUNT(столбец) могут давать разные результаты?** COUNT(*) учитывает все строки, а COUNT(столбец) — только строки, где значение столбца не равно NULL.
2. **Почему сумма выручки считается по sale_price?** Это цена, зафиксированная для конкретной позиции заказа; каталожная цена товара может изменяться.
3. **Как USAGE на схему связано с SELECT на таблицу?** Для обращения к объекту нужны права на схему, а для чтения данных — право SELECT на таблицу.
