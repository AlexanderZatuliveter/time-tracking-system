create table users (
    user_id bigint generated always as identity primary key,
    email text not null,
    name text not null,
    -- По этому поясу отчёты считают границы дня: timestamptz не хранит смещение
    time_zone text not null default 'UTC',
    -- Пусто, пока пароль не задан: такой пользователь не может войти по паролю
    password_hash text,
    clockify_id text constraint users_clockify_id_key unique
);

create unique index users_email_key on users (lower(email));
