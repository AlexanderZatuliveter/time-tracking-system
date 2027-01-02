-- Выполняется перед каждым тестом этой папки в его транзакции.
-- Номера заданы явно, чтобы тесты могли на них ссылаться.
insert into users (user_id, email, name) overriding system value
values (101, 'ann@example.com', 'Анна'), (102, 'bob@example.com', 'Борис');

insert into projects (project_id, name, color) overriding system value
values (301, 'Первый проект', '#03A9F4'), (302, 'Второй проект', '#F44336');

insert into tasks (task_id, project_id, name) overriding system value
values (401, 301, 'Задача');

insert into tags (tag_id, name) overriding system value
values (501, 'Тег');

insert into devices (device_id, user_id, name, platform) overriding system value
values (601, 101, 'Ноутбук Анны', 'ubuntu'), (602, 102, 'Компьютер Бориса', 'windows');
