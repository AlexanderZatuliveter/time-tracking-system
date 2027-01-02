-- Проект должен относиться к компании записи
select 'error' as expect, 'time_entries_project_id_fkey' as message, '23503' as code;

insert into time_entries (company_id, user_id, source, external_id, project_id, start_at, end_at)
values (201, 101, 'clockify', 'e1', 303, '2027-01-02 10:00+02', '2027-01-02 11:00+02');
