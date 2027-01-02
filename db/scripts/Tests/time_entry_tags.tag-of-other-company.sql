-- Тег должен относиться к компании записи
select 'error' as expect, 'time_entry_tags_tag_id_fkey' as message, '23503' as code;

insert into time_entries (company_id, user_id, source, external_id, start_at, end_at)
values (201, 101, 'clockify', 'e1', '2027-01-02 10:00+02', '2027-01-02 11:00+02');

insert into time_entry_tags (company_id, time_entry_id, tag_id)
select company_id, time_entry_id, 502 from time_entries;
