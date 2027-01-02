-- Выполняется перед каждым тестом этой папки в его транзакции.
-- Номера заданы явно, чтобы тесты могли на них ссылаться.
-- Вторая компания нужна тестам, которые проверяют изоляцию.
insert into companies (company_id, name) overriding system value
values (201, 'Первая компания'), (202, 'Вторая компания');

insert into users (company_id, user_id, email, name) overriding system value
values (201, 101, 'ann@example.com', 'Анна'), (201, 102, 'bob@example.com', 'Борис'),
       (202, 103, 'vera@example.com', 'Вера');

insert into projects (company_id, project_id, name, color) overriding system value
values (201, 301, 'Первый проект', '#03A9F4'), (201, 302, 'Второй проект', '#F44336'),
       (202, 303, 'Проект второй компании', '#4CAF50');

insert into tasks (company_id, task_id, project_id, name) overriding system value
values (201, 401, 301, 'Задача');

insert into tags (company_id, tag_id, name) overriding system value
values (201, 501, 'Тег'), (202, 502, 'Тег второй компании');

insert into devices (company_id, device_id, user_id, name, platform) overriding system value
values (201, 601, 101, 'Ноутбук Анны', 'ubuntu'), (201, 602, 102, 'Компьютер Бориса', 'windows');
