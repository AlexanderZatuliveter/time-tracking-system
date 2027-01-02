-- Компания записи та же, что у её пользователя
select 'error' as expect, 'time_entries_user_id_fkey' as message, '23503' as code;

insert into time_entries (company_id, user_id, source, external_id, start_at, end_at)
values (202, 101, 'clockify', 'e1', '2027-01-02 10:00+02', '2027-01-02 11:00+02');
