-- Справочники общие для всех пользователей компании.
-- Названия не уникальны: в Clockify можно удалить проект и создать другой с тем же
-- названием, а у нас удалённый остаётся архивным. Сопоставление идёт по clockify_id.

create table projects (
    company_id bigint not null constraint projects_company_id_fkey references companies,
    project_id bigint generated always as identity,
    name text not null,
    color text not null,
    archived boolean not null default false,
    clockify_id text,
    constraint projects_pkey primary key (company_id, project_id),
    constraint projects_clockify_id_key unique (company_id, clockify_id)
);

create table tasks (
    company_id bigint not null,
    task_id bigint generated always as identity,
    project_id bigint not null,
    name text not null,
    status text not null default 'ACTIVE',
    clockify_id text,
    constraint tasks_pkey primary key (company_id, task_id),
    constraint tasks_clockify_id_key unique (company_id, clockify_id),
    constraint tasks_status_check check (status in ('ACTIVE', 'DONE')),
    constraint tasks_project_id_fkey
        foreign key (company_id, project_id) references projects (company_id, project_id),
    -- Нужен внешнему ключу time_entries (company_id, project_id, task_id)
    constraint tasks_project_id_task_id_key unique (company_id, project_id, task_id)
);

create table tags (
    company_id bigint not null constraint tags_company_id_fkey references companies,
    tag_id bigint generated always as identity,
    name text not null,
    archived boolean not null default false,
    clockify_id text,
    constraint tags_pkey primary key (company_id, tag_id),
    constraint tags_clockify_id_key unique (company_id, clockify_id)
);
