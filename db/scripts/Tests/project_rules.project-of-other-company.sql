-- Правило не может назначить проект другой компании
select 'error' as expect, 'project_rules_project_id_fkey' as message, '23503' as code;

insert into project_rules (company_id, user_id, priority, app, project_id) values (201, 101, 1, 'firefox', 303);
