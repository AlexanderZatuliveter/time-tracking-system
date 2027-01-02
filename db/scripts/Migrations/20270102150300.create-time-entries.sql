-- Записи времени из Clockify и от наших клиентов.
-- Длительность не хранится, она вычисляется из start_at и end_at.
create table time_entries (
    time_entry_id bigint generated always as identity primary key,
    user_id bigint not null constraint time_entries_user_id_fkey references users,
    source text not null,
    -- id записи Clockify или id интервала от нашего клиента
    external_id text not null,
    project_id bigint constraint time_entries_project_id_fkey references projects,
    task_id bigint,
    description text not null default '',
    start_at timestamptz not null,
    end_at timestamptz not null,
    billable boolean not null default false,
    -- Проект выбран вручную: пересчёт по правилам такую запись не меняет
    project_is_manual boolean not null default false,
    device_id bigint,
    app text,
    -- Может содержать личное, в логи не выводить
    window_title text,

    -- Пользователь входит в ключ, чтобы клиент с чужим id не мог изменить чужую запись
    constraint time_entries_external_id_key unique (user_id, source, external_id),
    constraint time_entries_source_check check (source in ('clockify', 'tracker')),
    constraint time_entries_period_check check (end_at >= start_at),

    -- Задача относится к проекту записи. Внешний ключ не проверяется, если одно из
    -- полей пустое, поэтому задачу без проекта запрещает отдельная проверка.
    constraint time_entries_task_id_fkey
        foreign key (task_id, project_id) references tasks (task_id, project_id),
    constraint time_entries_task_check check (task_id is null or project_id is not null),

    -- Устройство принадлежит пользователю записи
    constraint time_entries_device_id_fkey
        foreign key (device_id, user_id) references devices (device_id, user_id),

    -- window_title у записей клиента может быть пустым: запись заголовков отключается
    constraint time_entries_tracker_fields_check check (
        case when source = 'tracker'
            then device_id is not null and app is not null
            else device_id is null and app is null and window_title is null
        end
    )
);

create index time_entries_user_id_start_at_idx on time_entries (user_id, start_at);

create table time_entry_tags (
    time_entry_id bigint not null
        constraint time_entry_tags_time_entry_id_fkey references time_entries on delete cascade,
    tag_id bigint not null constraint time_entry_tags_tag_id_fkey references tags,
    primary key (time_entry_id, tag_id)
);
