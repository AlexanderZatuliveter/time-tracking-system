-- Пустая строка входит в любой заголовок, поэтому запрещена
select 'error' as expect, 'project_rules_not_blank_check' as message, '23514' as code;

insert into project_rules (company_id, user_id, priority, title_contains, project_id) values (201, 101, 1, '', 301);
