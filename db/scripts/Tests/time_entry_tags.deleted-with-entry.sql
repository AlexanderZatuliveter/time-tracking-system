-- Вместе с записью удаляются её связи с тегами, сам тег остаётся
insert into time_entries (user_id, source, external_id, start_at, end_at)
values (101, 'clockify', 'e1', '2027-01-02 10:00+02', '2027-01-02 11:00+02');

insert into time_entry_tags (time_entry_id, tag_id) select time_entry_id, 501 from time_entries;

delete from time_entries;

select (select count(*) from time_entry_tags) as links, (select count(*) from tags) as tags;

select 'rows' as assert;

select 0::bigint as links, 1::bigint as tags;
