-- Правило без условий подошло бы к любой записи
select 'error' as expect, 'project_rules_condition_check' as message, '23514' as code;

insert into project_rules (company_id, user_id, priority, project_id) values (201, 101, 1, 301);
