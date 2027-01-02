-- Личные правила, по которым записи наших клиентов получают проект.
-- Срабатывает первое подходящее правило: с наименьшим priority.
create table project_rules (
    project_rule_id bigint generated always as identity primary key,
    user_id bigint not null constraint project_rules_user_id_fkey references users,
    priority integer not null,
    -- Условия. Пустое не проверяется, а если заданы оба, должны выполняться оба.
    app text,               -- совпадает с time_entries.app
    title_contains text,    -- входит в time_entries.window_title, регистр не важен
    project_id bigint not null constraint project_rules_project_id_fkey references projects,

    -- deferrable, чтобы переставить правила местами одним update
    constraint project_rules_priority_key unique (user_id, priority) deferrable,
    -- Правило без условий подошло бы к любой записи
    constraint project_rules_condition_check check (app is not null or title_contains is not null),
    constraint project_rules_not_blank_check check (app <> '' and title_contains <> '')
);
