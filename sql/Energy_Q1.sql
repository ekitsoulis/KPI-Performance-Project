select 
c.date,
c.offer,
c.answered,
c.agent_id,
c.total_talk,
c.total_acw,
c.total_hold,
c.asa,
c.abandon,
c.sla_met,
c.sla_over,
s.connection,
a.agent_name,
a.team,
a.effective_start_date,
a.effective_end_date
from call_stats c
inner join connection_stats s on c.agent_id = s.agent_id and s.date	= c.date 
inner join agent_info a on a.agent_id = c.agent_id and c.date > a.effective_start_date and c.date <= a.effective_end_date
where c.agent_id = 'AG015'