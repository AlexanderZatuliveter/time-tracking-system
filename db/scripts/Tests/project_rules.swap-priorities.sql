-- Правила можно поменять местами одним update. У другого пользователя свой порядок.
insert into project_rules (company_id, user_id, priority, app, title_contains, project_id)
values (201, 101, 1, 'code', 'time-tracking', 301), (201, 101, 2, 'code', null, 302), (201, 102, 1, null, 'почта', 302);

update project_rules set priority = 3 - priority where user_id = 101;

select user_id, priority, project_id from project_rules order by user_id, priority;

select 'rows' as assert;

select * from (values
    (101::bigint, 1, 302::bigint),
    (101::bigint, 2, 301::bigint),
    (102::bigint, 1, 302::bigint)
) as expected (user_id, priority, project_id);
