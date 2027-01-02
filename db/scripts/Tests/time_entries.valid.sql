-- Один и тот же external_id допустим у разных пользователей и источников.
-- Проект и заголовок окна могут быть пустыми, длительность нулевой.
insert into time_entries
    (company_id, user_id, source, external_id, project_id, task_id, device_id, app, window_title, start_at, end_at)
values
    (201, 101, 'clockify', 'e1', 301,  401,  null, null,      null,      '2027-01-02 10:00+02', '2027-01-02 11:00+02'),
    (201, 102, 'clockify', 'e1', 302,  null, null, null,      null,      '2027-01-02 10:00+02', '2027-01-02 11:00+02'),
    (201, 101, 'tracker',  'e1', null, null, 601,  'firefox', 'Главная', '2027-01-02 10:00+02', '2027-01-02 10:30+02'),
    (201, 102, 'tracker',  'e1', null, null, 602,  'firefox', null,      '2027-01-02 10:00+02', '2027-01-02 10:00+02');

select user_id, source, extract(epoch from end_at - start_at)::int as seconds, description, billable, project_is_manual
from time_entries
order by source, user_id;

select 'rows' as assert;

select * from (values
    (101::bigint, 'clockify', 3600, '', false, false),
    (102::bigint, 'clockify', 3600, '', false, false),
    (101::bigint, 'tracker',  1800, '', false, false),
    (102::bigint, 'tracker',  0,    '', false, false)
) as expected (user_id, source, seconds, description, billable, project_is_manual);
