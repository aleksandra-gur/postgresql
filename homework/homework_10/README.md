# Домашняя работа: SQL Academy — JOIN

**Студент:** Гурняк Александра  
**Группа:** 9/2-РПО-25/3

## Задание
Определить страну, в которой расположен город Зальцбург (Salzburg), используя связи между таблицами городов, регионов и стран.

## SQL-запрос
```sql
SELECT Countries.name AS country_name
FROM Cities
JOIN Regions ON Cities.regionid = Regions.id
JOIN Countries ON Regions.countryid = Countries.id
WHERE Cities.name = 'Salzburg';
```

## Результат
Запрос возвращает страну **Austria**. Решение принято платформой SQL Academy как верное.

## Что отработано
- объединение трёх таблиц с помощью `JOIN`;
- соединение по внешним и первичным ключам;
- фильтрация результата с помощью `WHERE`.