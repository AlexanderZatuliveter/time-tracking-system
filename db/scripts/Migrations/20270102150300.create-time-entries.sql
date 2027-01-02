-- Записи времени из Clockify и от наших клиентов.
-- Длительность не хранится, она вычисляется из start_at и end_at.
create table time_entries (
    company_id bigint not null,
    time_entry_id bigint generated always as identity,
    user_id bigint not null,
    source text not null,
    -- id записи Clockify или id интервала от нашего клиента
    external_id text not null,
    project_id bigint,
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

    constraint time_entries_pkey primary key (company_id, time_entry_id),
    -- Пользователь входит в ключ, чтобы клиент с чужим id не мог изменить чужую запись
    constraint time_entries_external_id_key unique (company_id, user_id, source, external_id),
    constraint time_entries_source_check check (source in ('clockify', 'tracker')),
    constraint time_entries_period_check check (start_at <= end_at),

    constraint time_entries_user_id_fkey
        foreign key (company_id, user_id) references users (company_id, user_id),
    constraint time_entries_project_id_fkey
        foreign key (company_id, project_id) references projects (company_id, project_id),

    -- Задача относится к проекту записи. Внешний ключ не проверяется, если одно из
    -- полей пустое, поэтому задачу без проекта запрещает отдельная проверка.
    constraint time_entries_task_id_fkey
        foreign key (company_id, project_id, task_id) references tasks (company_id, project_id, task_id),
    constraint time_entries_task_check check (task_id is null or project_id is not null),

    -- Устройство принадлежит пользователю записи
    constraint time_entries_device_id_fkey
        foreign key (company_id, user_id, device_id) references devices (company_id, user_id, device_id),

    -- window_title у записей клиента может быть пустым: запись заголовков отключается
    constraint time_entries_tracker_fields_check check (
        case when source = 'tracker'
            then device_id is not null and app is not null
            else device_id is null and app is null and window_title is null
        end
    )
);

create index time_entries_user_id_start_at_idx on time_entries (company_id, user_id, start_at);

create table time_entry_tags (
    company_id bigint not null,
    time_entry_id bigint not null,
    tag_id bigint not null,
    constraint time_entry_tags_pkey primary key (company_id, time_entry_id, tag_id),
    constraint time_entry_tags_time_entry_id_fkey
        foreign key (company_id, time_entry_id) references time_entries (company_id, time_entry_id)
        on delete cascade,
    constraint time_entry_tags_tag_id_fkey
        foreign key (company_id, tag_id) references tags (company_id, tag_id)
);
