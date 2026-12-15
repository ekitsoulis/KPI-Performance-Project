CREATE TABLE call_stats (
	date DATE,
	offer INT,
	answered INT,
	agent_id VARCHAR(10),
	total_talk FLOAT,
	total_acw FLOAT,
	total_hold FLOAT,
	asa FLOAT,
	abandon INT,
	sla_met INT,
	sla_over INT
);

CREATE TABLE connection_stats (
	date DATE,
	agent_id VARCHAR(10),
	connection INT
);
CREATE TABLE agent_info (
	agent_id VARCHAR(10),
	agent_name VARCHAR(MAX),
	team VARCHAR(50),
	effective_start_date DATE,
	effective_end_date DATE
);
select * from call_stats
select * from connection_stats
select * from agent_info