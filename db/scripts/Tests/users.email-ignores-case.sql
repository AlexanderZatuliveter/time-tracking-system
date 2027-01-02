-- Почта уникальна внутри компании без учёта регистра
select 'error' as expect, 'users_email_key' as message, '23505' as code;

insert into users (company_id, email, name) values (201, 'ANN@Example.com', 'Другая Анна');
