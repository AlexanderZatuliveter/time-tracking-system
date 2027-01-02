-- Статус задачи только ACTIVE или DONE
select 'error' as expect, 'tasks_status_check' as message, '23514' as code;

insert into tasks (project_id, name, status) values (301, 'Задача', 'ARCHIVED');
