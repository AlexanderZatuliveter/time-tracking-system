-- Устройство относится к той же компании, что и его пользователь
select 'error' as expect, 'devices_user_id_fkey' as message, '23503' as code;

insert into devices (company_id, user_id, name, platform) values (201, 103, 'Ноутбук', 'ubuntu');
