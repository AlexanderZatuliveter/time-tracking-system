-- Справочники общие для всех пользователей.
-- Названия не уникальны: в Clockify можно удалить проект и создать другой с тем же
-- названием, а у нас удалённый остаётся архивным. Сопоставление идёт по clockify_id.

create table projects (
    project_id bigint generated always as identity primary key,
    name text not null,
    color text not null,
    archived boolean not null default false,
    clockify_id text constraint projects_clockify_id_key unique
);

create table tasks (
    task_id bigint generated always as identity primary key,
    project_id bigint not null constraint tasks_project_id_fkey references projects,
    name text not null,
    status text not null default 'ACTIVE',
    clockify_id text constraint tasks_clockify_id_key unique,
    constraint tasks_status_check check (status in ('ACTIVE', 'DONE')),
    -- Нужен внешнему ключу time_entries (task_id, project_id)
    constraint tasks_task_id_project_id_key unique (task_id, project_id)
);

create table tags (
    tag_id bigint generated always as identity primary key,
    name text not null,
    archived boolean not null default false,
    clockify_id text constraint tags_clockify_id_key unique
);
