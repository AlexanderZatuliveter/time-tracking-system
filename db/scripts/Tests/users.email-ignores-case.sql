-- Почта уникальна без учёта регистра
select 'error' as expect, 'users_email_key' as message, '23505' as code;

insert into users (email, name) values ('ANN@Example.com', 'Другая Анна');
