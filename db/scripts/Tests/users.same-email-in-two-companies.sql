-- Одна почта может быть в нескольких компаниях: при входе пользователь выбирает компанию
insert into users (company_id, email, name) values (202, 'ann@example.com', 'Анна');

select company_id, name from users where lower(email) = 'ann@example.com' order by company_id;

select 'rows' as assert;

select * from (values
    (201::bigint, 'Анна'),
    (202::bigint, 'Анна')
) as expected (company_id, name);
