-- Вместе с записью удаляются её связи с тегами, сам тег остаётся
insert into time_entries (company_id, user_id, source, external_id, start_at, end_at)
values (201, 101, 'clockify', 'e1', '2027-01-02 10:00+02', '2027-01-02 11:00+02');

insert into time_entry_tags (company_id, time_entry_id, tag_id)
select company_id, time_entry_id, 501 from time_entries;

delete from time_entries;

select (select count(*) from time_entry_tags) as links, (select count(*) from tags where tag_id = 501) as tags;

select 'rows' as assert;

select 0::bigint as links, 1::bigint as tags;
