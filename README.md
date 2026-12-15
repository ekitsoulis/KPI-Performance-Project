# Energy Plus | Contact Centre KPI & Performance Analysis

**A business intelligence project using SQL Server, Power BI and DAX to monitor contact centre operations, sales performance and service quality.**

![Energy Plus – Contact Centre KPI and Performance Analysis](images/project-cover.webp.png)

## Project overview

Energy Plus is a fictional electricity provider with a contact centre. In this case study, managers rely on manually maintained spreadsheets and inconsistent reports to monitor sales activity, service levels and agent productivity.

The objective of this project was to develop an interactive Power BI report, supported by SQL Server, which brings these metrics together and allows managers to assess performance at contact centre, team and individual agent level.

To develop the report, I integrated the operational data, accounted for changes in team assignments over time, calculated the relevant KPIs and designed report pages according to the information needs of each management level.

## Business problem

Without a centralised report, it is difficult for managers to determine whether targets are being met and, when they are not, identify where further investigation is necessary. It also makes it more difficult to compare the performance of teams across different reporting periods.

Taking these limitations into account, I designed the report to address the following business questions:

| Management level | Business question |
| --- | --- |
| Contact centre | Are monthly sales and service targets being achieved? |
| Team leader | How do agents within my team perform against their targets? |
| Agent manager | Which aspects of an individual agent's performance require attention? |
| Senior management | How does performance vary across teams, and where should further investigation focus? |

## Business requirements and KPI targets

The KPIs cover three aspects of contact centre performance: sales, service quality and operational efficiency. The business targets and benchmarks used in the report are as follows:

| KPI | Target | Scope |
| --- | ---: | --- |
| Connections | 1,800 per month | Contact centre |
| Connections | 100 per month | Individual agent |
| Connection conversion rate | 10% benchmark | Agent performance |
| Answer rate | At least 95% | Service performance |
| Abandonment rate | At most 5% | Service performance |
| Service level | At least 75% | Service performance |
| Average handling time (AHT) | At most 480 seconds | Operational efficiency |

The report also monitors calls offered, answered and abandoned, average talk time, average hold time and after-call work.

In the monthly trend charts, connection targets remain fixed, even when multiple months are selected. This allows managers to assess each month against the same target.

## Technical architecture

```mermaid
flowchart LR
    A[call_stats] --> D[SQL Server reporting query]
    B[connection_stats] --> D
    C[agent_info] --> D
    D --> E[Power Query]
    E --> F[Power BI semantic model]
    F --> G[DAX measures]
    G --> H[Interactive dashboards]
```

| Technology | Role |
| --- | --- |
| SQL Server and SSMS | Store and integrate source tables; construct the reporting dataset |
| SQL | Join call, connection and historical agent information |
| Power Query | Connect to the reporting dataset and prepare it for analysis |
| DAX | Calculate KPIs, evaluate targets and control dynamic visual behaviour |
| Power BI | Build interactive management reports and performance visualisations |

## Data sources and preparation

I used three source tables to construct the reporting dataset:

| Table | Contents |
| --- | --- |
| `call_stats` | Call volumes, handling durations, abandonment and service-level information |
| `connection_stats` | Sales connections by agent and date |
| `agent_info` | Agent identifiers, names, team assignments and the dates for which those assignments are effective |

I joined the call and connection records using the agent identifier and reporting date. I then joined the agent information, taking into account the dates for which each team assignment was valid.

The resulting dataset contains the operational and sales metrics alongside the corresponding agent and team information required for the report.

![Dataset architecture and SQL data integration](images/dataset-overview.webp.png)

## Key technical challenge: historical team attribution

![Historical team attribution using effective-date logic](images/historical-team-attribution.webp.png)

One of the technical challenges was determining which team an agent belonged to at the time of each recorded activity. Since agents may move between teams over time, using their current team assignment for historical records could lead to misleading performance comparisons.

To address this, I used a temporal join, taking into account the effective start and end dates of each team assignment. Whilst this approach follows the principle of historical attribution associated with Slowly Changing Dimensions Type 2 (SCD Type 2), it does not necessarily imply that the entire model implements a formal SCD Type 2 architecture.

```sql
SELECT
    C.date,
    C.offer,
    C.answered,
    C.agent_id,
    C.total_talk,
    C.total_acw,
    C.total_hold,
    C.asa,
    C.abandon,
    C.sla_met,
    C.sla_over,
    S.connection,
    A.agent_name,
    A.team,
    A.effective_start_date,
    A.effective_end_date
FROM call_stats C
INNER JOIN connection_stats S
    ON S.agent_id = C.agent_id
    AND C.date = S.date
INNER JOIN agent_info A
    ON A.agent_id = C.agent_id
    AND C.date >= A.effective_start_date
    AND C.date <= A.effective_end_date;
```

The date-range condition ensures that each matching record is associated with the team to which the agent belonged at the time of the activity, rather than their most recent team assignment.

For this approach to produce reliable results, the validity periods of an agent’s team assignments must not overlap, and the call and connection records must have compatible granularity. Furthermore, since I used inner joins, records without a corresponding match are excluded. These are important considerations when validating the dataset.

## KPI calculation and report design

I used DAX measures to calculate the KPIs within the selected filter context. Cards, gauges, trend charts, comparative charts and matrices allow managers to review the overall results and examine them in more detail.

To make deviations from the targets easier to identify, I used conditional formatting, including DAX measures with `SWITCH(TRUE())`. I also added fixed monthly connection targets so that performance can be assessed against consistent targets across reporting periods.

To allow managers to examine service performance within the same monthly trend chart, I used a performance metric selector for Service Level, Answer Rate and Abandoned Rate. DAX measures determine the corresponding target, comparison direction, chart title, colours and vertical axis maximum according to the selected metric. A context-sensitive tooltip title identifies the reporting month when a single month is in context.

For the monthly connections analysis, I developed an SVG-based bullet chart using DAX. Each bar represents the actual number of connections, with a reference marker indicating the monthly target of 1,800. The bars use a common scale based on the highest value across the selected months or the target, whichever is greater, with additional space for readability. This allows managers to compare monthly results against the same target without each row using an independent scale.

The year and month slicers are synchronised across the operational report pages, whilst the agent and team selectors allow managers to focus on specific agents or teams where appropriate.

For the visual design, I chose navy and ivory as the primary colours, with muted teal and burnt terracotta to distinguish between performance states and data categories. A lighter shade of teal is used for service-level table formatting when the target is met, whilst slate grey serves as the default colour for unsupported metric selections and as the target marker in the bullet chart. The aim was to maintain a consistent design across the report and make deviations from the targets easy to identify.

## Power BI report pages

The report consists of five pages, each designed to address different reporting and analytical needs.

### DAX & Analytical Calculations

The Power BI semantic model incorporates 37 explicit DAX measures supporting operational performance monitoring, connection rate analysis, call handling efficiency, KPI target evaluation, conditional formatting, dynamic visual behaviour, SVG-based visualisation and report metadata.

The complete [DAX Measures Documentation](dax/DAX_Measures.md) provides the original measure definitions, business purposes, calculation logic and implementation considerations.

### 1. Summary & Glossary

The first page outlines the purpose of the report, its ownership, the business objectives and the definitions of the KPIs. It serves as a reference for those using the report, so that the metrics can be interpreted consistently.

![Illustrative Summary and Glossary](screenshots/summary-glossary.webp)

*Illustrative presentation of the Power BI reporting solution.*

### 2. Contact Centre Operations


This page provides an overview of contact centre performance over time. By examining monthly connections, service level, call volumes, abandonment and call-handling metrics, managers can assess whether targets are being met and identify periods that require further investigation. The monthly KPI selector allows managers to switch between service level, answer rate and abandonment rate, whilst the connections bullet charts provide a compact comparison of monthly results against the sales target.

![Illustrative contact centre performance dashboard](images/contact-center.webp)

*Illustrative presentation of the Power BI reporting solution.*

### 3. Agent Operations

Using the agent selector and time filters, managers can assess an individual agent’s monthly connections, conversion rate, service performance and call-handling metrics. This can help identify areas where additional coaching may be beneficial, as well as recognise strong performance.

![Illustrative agent operations performance dashboard](screenshots/agent-performance.webp)

*Illustrative presentation of the Power BI reporting solution.*

### 4. Team Operations

Team leaders can select a team and compare the performance of its agents in terms of sales, call activity and operational metrics. Whilst team averages provide an overview of performance, examining individual results allows managers to identify differences that may otherwise go unnoticed.

![Illustrative team operations performance dashboard](screenshots/team-performance.webp)

*Illustrative presentation of the Power BI reporting solution.*

### 5. Cross-Team Performance

This page allows senior managers to compare teams in terms of connections, conversion rate, average handling time and service level, identify differences in performance and determine where further investigation should be prioritised.

![Illustrative cross team performance dashboard](screenshots/cross-team.webp)

*Illustrative presentation of the Power BI reporting solution.*

## Analytical workflow and decision support

The purpose of the report is not simply to present KPIs, but to help managers understand where further analysis is required before making a decision. The table below illustrates how different performance indicators could inform that process.

| Performance signal | Follow-up analysis | Potential management action |
| --- | --- | --- |
| Monthly connections below target | Compare call volumes and conversion performance | Investigate sales opportunities, call allocation or coaching needs |
| Service level below target | Examine call volumes, abandonment and handling time | Review staffing and workload distribution |
| Low individual conversion rate | Compare call activity and conversion over several periods | Identify potential training or coaching opportunities |
| Differences between teams | Compare performance within the same reporting period | Investigate operational practices and resource allocation |
| High average handling time | Examine talk time, hold time and after-call work | Investigate process inefficiencies or training requirements |

Whilst a deviation from a target can indicate that further analysis is needed, it is insufficient on its own to establish the cause. The examples above illustrate possible actions; they do not represent causes established by the simulated data or interventions that have been tested.

## Expected business value

Having the relevant data and KPIs available in one report can reduce reliance on separate spreadsheets and provide managers at different levels with a common reference. This allows for more consistent monitoring of KPIs, easier comparisons over time and a more focused investigation of performance gaps.

Since this is a simulated case study, I have not established whether the report improves productivity, sales, service quality or reporting time in practice. The project demonstrates how operational data can be used to develop a reporting solution that supports business decision-making and could be adapted to a real contact centre.

![Expected business benefits of the reporting solution](images/project-outcome.webp.png)

*Anticipated business benefits within the simulated case study.*

## Assumptions and limitations

- The business scenario is fictional, and the expected benefits have not been verified in an actual operating environment.
- Accurate historical team attribution depends on the quality and completeness of the effective-date records and on compatible granularity across the source tables.
- When comparing performance, differences in call exposure, workload and the selected reporting period should be taken into account. A deviation from a KPI target does not establish its cause.
- The dynamic KPI chart is designed for a single metric selection. Its vertical axis maximums are predefined for each metric and may need to be reviewed if observed values exceed those limits.
- The connection bullet charts are intended for monthly comparisons. Fixed connection targets are not automatically adjusted for longer reporting periods.
- Reviewing the report settings is not equivalent to executing and reconciling all DAX measures. A complete independent numerical validation and measurement of operational impact are outside the scope of this documented case study.

## Skills demonstrated

**Data engineering and preparation:** SQL, relational joins, effective-date logic, historical data attribution, data integration and Power Query.

**Business intelligence:** DAX, KPI reporting, semantic modelling, interactive report design, conditional formatting, dynamic metric selection, context-sensitive visual formatting and SVG-based performance visualisation.

**Business analysis:** translating business requirements into measurable KPIs, analysing performance at multiple organisational levels and designing decision-support workflows.
