-- Задача относится к той же компании, что и её проект
select 'error' as expect, 'tasks_project_id_fkey' as message, '23503' as code;

insert into tasks (company_id, project_id, name) values (201, 303, 'Задача');
