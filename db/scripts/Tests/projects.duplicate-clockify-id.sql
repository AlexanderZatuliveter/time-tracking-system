-- Один проект Clockify не попадает в базу дважды
select 'error' as expect, 'projects_clockify_id_key' as message, '23505' as code;

insert into projects (company_id, name, color, clockify_id)
values (201, 'Проект', '#03A9F4', 'c1'), (201, 'Переименованный проект', '#03A9F4', 'c1');
