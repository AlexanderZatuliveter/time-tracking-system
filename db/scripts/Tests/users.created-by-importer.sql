-- Загрузчик создаёт пользователей без пароля. Пустой clockify_id может повторяться:
-- он пуст и у всех пользователей из setup.test.sql.
insert into users (company_id, email, name, clockify_id) values (201, 'carl@example.com', 'Карл', 'u1');

select time_zone, password_hash, clockify_id from users order by user_id;

select 'rows-unordered' as assert;

select 'UTC' as time_zone, null::text as password_hash, null::text as clockify_id
union all select 'UTC', null, null
union all select 'UTC', null, null
union all select 'UTC', null, 'u1';
