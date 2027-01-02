-- Данные компаний изолированы друг от друга. Каждый запрос идёт в рамках одной компании,
-- поэтому company_id есть в каждой таблице и стоит первым во всех ключах, включая первичные.
-- Внешние ключи с ним не дают сослаться на данные чужой компании.
create table companies (
    company_id bigint generated always as identity constraint companies_pkey primary key,
    name text not null,
    -- Идентификатор рабочего пространства Clockify
    clockify_id text constraint companies_clockify_id_key unique
);
