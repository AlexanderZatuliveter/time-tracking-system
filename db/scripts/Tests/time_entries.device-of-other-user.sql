-- Устройство должно принадлежать пользователю записи
select 'error' as expect, 'time_entries_device_id_fkey' as message, '23503' as code;

insert into time_entries (user_id, source, external_id, device_id, app, start_at, end_at)
values (101, 'tracker', 'e1', 602, 'firefox', '2027-01-02 10:00+02', '2027-01-02 11:00+02');
