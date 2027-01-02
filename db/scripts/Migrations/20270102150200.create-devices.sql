-- Устройства, на которых работают наши клиенты
create table devices (
    company_id bigint not null,
    device_id bigint generated always as identity,
    user_id bigint not null,
    name text not null,
    platform text not null,
    constraint devices_pkey primary key (company_id, device_id),
    constraint devices_user_id_fkey
        foreign key (company_id, user_id) references users (company_id, user_id),
    -- Нужен внешнему ключу time_entries (company_id, user_id, device_id)
    constraint devices_user_id_device_id_key unique (company_id, user_id, device_id)
);
