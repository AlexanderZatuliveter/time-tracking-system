-- Устройства, на которых работают наши клиенты
create table devices (
    device_id bigint generated always as identity primary key,
    user_id bigint not null constraint devices_user_id_fkey references users,
    name text not null,
    platform text not null,
    -- Нужен внешнему ключу time_entries (device_id, user_id)
    constraint devices_device_id_user_id_key unique (device_id, user_id)
);
