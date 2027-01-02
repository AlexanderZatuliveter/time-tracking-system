-- Один проект Clockify не попадает в базу дважды
select 'error' as expect, 'projects_clockify_id_key' as message, '23505' as code;

insert into projects (name, color, clockify_id)
values ('Проект', '#03A9F4', 'c1'), ('Переименованный проект', '#03A9F4', 'c1');
