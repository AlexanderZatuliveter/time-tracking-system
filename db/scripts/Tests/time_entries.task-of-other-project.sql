-- Задача должна относиться к проекту записи
select 'error' as expect, 'time_entries_task_id_fkey' as message, '23503' as code;

insert into time_entries (company_id, user_id, source, external_id, project_id, task_id, start_at, end_at)
values (201, 101, 'clockify', 'e1', 302, 401, '2027-01-02 10:00+02', '2027-01-02 11:00+02');
