-- Статус задачи только ACTIVE или DONE
select 'error' as expect, 'tasks_status_check' as message, '23514' as code;

insert into tasks (company_id, project_id, name, status) values (201, 301, 'Задача', 'ARCHIVED');
