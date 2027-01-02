-- Повторная отправка не создаёт вторую запись
select 'error' as expect, 'time_entries_external_id_key' as message, '23505' as code;

insert into time_entries (company_id, user_id, source, external_id, start_at, end_at)
values (201, 101, 'clockify', 'e1', '2027-01-02 10:00+02', '2027-01-02 11:00+02'),
       (201, 101, 'clockify', 'e1', '2027-01-02 12:00+02', '2027-01-02 13:00+02');
