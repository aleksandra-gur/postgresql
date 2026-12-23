```sql
-- ============================================
-- HW07. Соединения таблиц в SQL
-- PostgreSQL
-- ============================================


-- ЭТАП 1. Создание схемы и таблиц

CREATE SCHEMA IF NOT EXISTS hw07;
SET search_path TO hw07;

DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

CREATE TABLE departments (
    department_id INTEGER PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL
);

CREATE TABLE employees (
    employee_id INTEGER PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    department_id INTEGER REFERENCES departments(department_id),
    mentor_id INTEGER REFERENCES employees(employee_id)
);


-- ЭТАП 2. Добавление исходных данных

INSERT INTO departments (department_id, department_name)
VALUES
(1, 'Разработка'),
(2, 'Дизайн'),
(3, 'Поддержка'),
(4, 'Аналитика');

INSERT INTO employees
(employee_id, employee_name, department_id, mentor_id)
VALUES
(1, 'Анна', 1, NULL),
(2, 'Борис', 1, 1),
(3, 'Вера', 2, 1),
(4, 'Глеб', NULL, NULL),
(5, 'Дина', 3, 3);


-- ЭТАП 3. INNER JOIN

-- Выводит сотрудников, у которых есть назначенный отдел.
SELECT
    e.employee_id,
    e.employee_name,
    d.department_id,
    d.department_name
FROM employees AS e
INNER JOIN departments AS d
    ON e.department_id = d.department_id
ORDER BY e.employee_id;


-- ЭТАП 4. LEFT JOIN

-- Сохраняет всех сотрудников, даже если у них нет отдела.
SELECT
    e.employee_id,
    e.employee_name,
    d.department_id,
    d.department_name
FROM employees AS e
LEFT JOIN departments AS d
    ON e.department_id = d.department_id
ORDER BY e.employee_id;

-- NULL в названии отдела у Глеба означает,
-- что сотрудник пока не закреплён ни за одним отделом.


-- ЭТАП 5. RIGHT JOIN

-- Сохраняет все отделы, включая отделы без сотрудников.
SELECT
    e.employee_id,
    e.employee_name,
    d.department_id,
    d.department_name
FROM employees AS e
RIGHT JOIN departments AS d
    ON e.department_id = d.department_id
ORDER BY d.department_id, e.employee_id;


-- ЭТАП 6. FULL JOIN

-- Сохраняет всех сотрудников и все отделы,
-- включая записи без соответствия с другой стороны.
SELECT
    e.employee_id,
    e.employee_name,
    d.department_id,
    d.department_name
FROM employees AS e
FULL JOIN departments AS d
    ON e.department_id = d.department_id
ORDER BY
    COALESCE(d.department_id, e.department_id),
    e.employee_id;


-- ЭТАП 7. LEFT JOIN и IS NULL

-- Находит отделы, в которых нет сотрудников.
SELECT
    d.department_id,
    d.department_name
FROM departments AS d
LEFT JOIN employees AS e
    ON d.department_id = e.department_id
WHERE e.employee_id IS NULL
ORDER BY d.department_id;


-- ЭТАП 8. CROSS JOIN

-- Создаёт все возможные сочетания сотрудников и отделов.
SELECT
    e.employee_name,
    d.department_name
FROM employees AS e
CROSS JOIN departments AS d
ORDER BY e.employee_id, d.department_id;

-- Эти сочетания показывают все возможные варианты
-- распределения сотрудников по отделам.


-- ЭТАП 9. Дополнительное задание: SELF JOIN

-- Выводит каждого сотрудника и имя его наставника.
-- LEFT JOIN сохраняет сотрудников без наставника.
SELECT
    e.employee_id,
    e.employee_name,
    m.employee_name AS mentor_name
FROM employees AS e
LEFT JOIN employees AS m
    ON e.mentor_id = m.employee_id
ORDER BY e.employee_id;


-- ЭТАП 10. Ответы на вопросы

/*
1. LEFT JOIN сохраняет все строки левой таблицы,
а RIGHT JOIN — все строки правой таблицы.

2. FULL JOIN добавляет строки, у которых нет
соответствия в другой таблице, с обеих сторон.

3. CROSS JOIN создаёт все возможные сочетания строк.
В данном случае 5 сотрудников умножаются на 4 отдела:
5 * 4 = 20 строк.

4. Разработка встречается несколько раз, потому что
в этом отделе работают несколько сотрудников.
Один отдел может соответствовать нескольким сотрудникам,
поэтому при соединении образуется несколько строк.

5. NULL у Глеба означает отсутствие назначенного отдела.
NULL у Аналитики в результате RIGHT JOIN означает,
что в этом отделе пока нет сотрудников.

6. При FULL JOIN сохраняются оба случая:
сотрудник без отдела и отдел без сотрудников.
*/


-- ЭТАП 11. Проектный шаг: учёт книг в библиотеке

/*
Полезный запрос для базы библиотеки — просмотр выдач книг.

Для этого нужно соединить таблицы:
- Выдача и Читатель — по номеру читательского билета;
- Выдача и Экземпляр — по ISBN и инвентарному номеру;
- Экземпляр и Книга — по ISBN;
- Выдача и Сотрудник — по табельному номеру.

Результат — список выданных книг с информацией
о читателе, книге и сотруднике, оформившем выдачу.
*/
```