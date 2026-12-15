--Alice Carter moves from team 1 to team 3 on 01/04/2025
--Olivia Fraser move from team 3 to team 1 on 01/05/2025
select * from agent_info
order by agent_id
update agent_info set effective_end_date = '2025-03-31'
where agent_id = 'AG001'

insert agent_info (agent_id, agent_name, team, effective_start_date, effective_end_date)
values ('AG001', 'Alice Carter', 'Team 3', '2025-04-01', '9999-12-31');

update agent_info set effective_end_date = '2025-04-30'
where agent_id = 'AG015'

insert agent_info (agent_id, agent_name, team, effective_start_date, effective_end_date)
values ('AG015', 'Olivia Fraser', 'Team 1', '2025-05-01', '9999-12-31');