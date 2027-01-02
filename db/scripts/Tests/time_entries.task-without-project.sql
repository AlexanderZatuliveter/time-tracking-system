-- Задачи без проекта не бывает
select 'error' as expect, 'time_entries_task_check' as message, '23514' as code;

insert into time_entries (company_id, user_id, source, external_id, task_id, start_at, end_at)
values (201, 101, 'clockify', 'e1', 401, '2027-01-02 10:00+02', '2027-01-02 11:00+02');
