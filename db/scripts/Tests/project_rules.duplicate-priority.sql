-- У правил одного пользователя разный приоритет, иначе порядок неясен
select 'error' as expect, 'project_rules_priority_key' as message, '23505' as code;

insert into project_rules (company_id, user_id, priority, app, project_id)
values (201, 101, 1, 'firefox', 301), (201, 101, 1, 'code', 302);
