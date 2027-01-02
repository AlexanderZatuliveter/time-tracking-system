-- Все первичные, уникальные и внешние ключи начинаются с company_id.
-- Если тест упал на новой таблице, добавьте company_id в её ключ. Исключение указано внизу.
with keys as (
    select indrelid as table_oid, indexrelid::regclass::text as key_name, indkey[0] as first_column
    from pg_index
    where indisunique
    union all
    select conrelid, conname, conkey[1]
    from pg_constraint
    where contype = 'f'
)
select keys.key_name
from keys
join pg_class on pg_class.oid = keys.table_oid
left join pg_attribute
    on pg_attribute.attrelid = keys.table_oid and pg_attribute.attnum = keys.first_column
where pg_class.relnamespace = 'public'::regnamespace
    and pg_attribute.attname is distinct from 'company_id';

select 'rows-unordered' as assert;

select * from (values
    ('companies_clockify_id_key')  -- рабочее пространство Clockify определяет компанию
) as expected (key_name);
