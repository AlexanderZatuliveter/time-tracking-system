create table users (
    company_id bigint not null constraint users_company_id_fkey references companies,
    user_id bigint generated always as identity,
    email text not null,
    name text not null,
    -- Владельцев у компании может быть несколько
    is_owner boolean not null default false,
    -- По этому поясу отчёты считают границы дня: timestamptz не хранит смещение
    time_zone text not null default 'UTC',
    -- Пусто, пока пароль не задан: такой пользователь не может войти по паролю
    password_hash text,
    clockify_id text,
    constraint users_pkey primary key (company_id, user_id),
    constraint users_clockify_id_key unique (company_id, clockify_id)
);

-- Почта уникальна внутри компании. При входе компания ещё неизвестна, её находят по почте.
-- Если пользователь обнаружен в двух компаниях, появляется выбор компании для входа.
create unique index users_email_key on users (company_id, lower(email));

