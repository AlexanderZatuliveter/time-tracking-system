-- Владельцев у компании может быть несколько, по умолчанию пользователь не владелец
update users set is_owner = true where company_id = 201 and user_id in (101, 102);

select user_id, is_owner from users order by user_id;

select 'rows' as assert;

select * from (values
    (101::bigint, true),
    (102::bigint, true),
    (103::bigint, false)
) as expected (user_id, is_owner);
