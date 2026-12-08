# DAX Measures Documentation

**Project:** Energy Plus — Contact Centre KPI & Performance Analysis  
**Platform:** Microsoft Power BI | Data Analysis Expressions (DAX)

## Overview

This document records the 31 explicit DAX measures exported from the Power BI semantic model. The measures support call handling and service-level monitoring, connection performance, handling-time analysis, KPI thresholds, conditional formatting and report metadata.

The original measure names and expressions are retained, including existing spelling and duplicate calculations. The `DEFINE` and `EVALUATE SUMMARIZECOLUMNS` query wrappers are omitted because they are export scaffolding, not individual model measures. Expressions are presented in standalone Power BI measure syntax. The output descriptions below indicate the intended representation; model-level format settings were not included in the export.

## Contents

- [Call handling and service level](#1-call-handling-and-service-level) — 3 measures
- [Sales and connection performance](#2-sales-and-connection-performance) — 2 measures
- [Handling time and productivity](#3-handling-time-and-productivity) — 4 measures
- [KPI targets](#4-kpi-targets) — 4 measures
- [Conditional formatting](#5-conditional-formatting) — 8 measures
- [Duration display formatting](#6-duration-display-formatting) — 4 measures
- [Report metadata](#7-report-metadata) — 6 measures
- [Implementation notes](#8-implementation-notes)

## KPI reference

| KPI | Calculation | Target | Target-met condition |
| --- | --- | --- | --- |
| Answer rate | Answered / offered calls | 95% | ≥ 95% |
| Abandonment rate | Abandoned / offered calls | 5% | ≤ 5% |
| Service level | SLA-met / offered calls | 75% | ≥ 75% |
| Average handling time (AHT) | (Talk + hold + ACW) / answered calls | 480 | ≤ 480 |
| Total connections | Sum of connections | 1,800 | ≥ 1,800 |
| Agent connections | Sum of connections in agent context | 100 | ≥ 100 |
| Connection rate | Connections / answered calls | 10% | ≥ 10% |

The duration measures are intended to use seconds, as indicated by the time-display expressions. Targets are evaluated in the current filter context; no target scaling by reporting period is implemented in the exported formulas.

**Conditional formatting palette:** `#287D78` (target met); `#BB663F` (target not met).

## 1. Call handling and service level

**Home table:** `Energy_Plus_Table`

### answered_calls%

Share of offered calls that were answered.

```dax
answered_calls% = SUM(Energy_Plus_Table[answered])/SUM(Energy_Plus_Table[offer])
```

**Output:** Percentage.

### abandonded_calls%

Share of offered calls that were abandoned.

```dax
abandonded_calls% = SUM(Energy_Plus_Table[abandon]) / SUM(Energy_Plus_Table[offer])
```

**Output:** Percentage.

### Service Level %

Share of offered calls recorded as meeting the service-level criterion. The underlying SLA time threshold is not defined by this measure.

```dax
Service Level % = SUM(Energy_Plus_Table[sla_met]) / SUM(Energy_Plus_Table[offer])
```

**Output:** Percentage.

## 2. Sales and connection performance

**Home table:** `Energy_Plus_Table`

### connection_rate

Share of answered calls resulting in a connection.

```dax
connection_rate = sum(Energy_Plus_Table[connection])/ SUM(Energy_Plus_Table[answered] )
```

**Output:** Percentage.

### Connection %

Calculates the same connection-to-answered-call ratio as `connection_rate`.

```dax
Connection % = SUM(Energy_Plus_Table[connection]) / SUM(Energy_Plus_Table[answered])
```

**Output:** Percentage.

## 3. Handling time and productivity

**Home table:** `Energy_Plus_Table`

### AHT

Average handling time per answered call, including talk, hold and after-call work.

```dax
AHT = (SUM(Energy_Plus_Table[total_talk]) + SUM(Energy_Plus_Table[total_hold]) + SUM(Energy_Plus_Table[total_acw]))/ SUM(Energy_Plus_Table[answered])
```

**Output:** Numeric duration.

### ACW

Average after-call work duration per answered call.

```dax
ACW = SUM(Energy_Plus_Table[total_acw]) / SUM(Energy_Plus_Table[answered])
```

**Output:** Numeric duration.

### AVG Hold

Average hold duration per answered call, not per call placed on hold.

```dax
AVG Hold = SUM(Energy_Plus_Table[total_hold]) / SUM(Energy_Plus_Table[answered])
```

**Output:** Numeric duration.

### Avg Talk Time

Average talk duration per answered call.

```dax
Avg Talk Time = SUM(Energy_Plus_Table[total_talk]) / SUM(Energy_Plus_Table[answered])
```

**Output:** Numeric duration.

## 4. KPI targets

**Home table:** `Energy_Plus_Table`

### Answer Target

Minimum answer-rate target of 95%.

```dax
Answer Target = 0.95
```

**Output:** Percentage.

### Abandoned Target

Maximum abandonment-rate target of 5%.

```dax
Abandoned Target = 0.05
```

**Output:** Percentage.

### Service Level Target

Minimum service-level target of 75%.

```dax
Service Level Target = 0.75
```

**Output:** Percentage.

### AHT Target

Maximum average handling time of 480 source time units (8 minutes if the units are seconds).

```dax
AHT Target = 480
```

**Output:** Numeric duration.

## 5. Conditional formatting

**Home table:** `Energy_Plus_Table`

### Connections KPI colour

Returns the target-met colour when total connections reach 1,800 in the current filter context.

```dax
Connections KPI colour = SWITCH(
    TRUE()
    , SUM(Energy_Plus_Table[connection]) >= 1800, "#287D78", "#BB663F")
```

**Output:** Text (hex colour).

### Answer KPI Colour

Returns the target-met colour when the answer rate is at least 95%.

```dax
Answer KPI Colour = SWITCH(
    TRUE()
    , Energy_Plus_Table[answered_calls%] >= 0.95, "#287D78"
    , "#BB663F"
)
```

**Output:** Text (hex colour).

### Abandoned KPI Colour

Returns the target-met colour when the abandonment rate is at most 5%.

```dax
Abandoned KPI Colour = SWITCH(
    TRUE()
    , Energy_Plus_Table[abandonded_calls%] <= 0.05, "#287D78"
    , "#BB663F"
)
```

**Output:** Text (hex colour).

### Service Level KPI Colour

Returns the target-met colour when the service level is at least 75%.

```dax
Service Level KPI Colour = SWITCH(
    TRUE()
    , Energy_Plus_Table[Service Level %] >= 0.75 , "#287D78"
    , "#BB663F"
 )
```

**Output:** Text (hex colour).

### AHT KPI Colour

Returns the target-met colour when average handling time is at most 480.

```dax
AHT KPI Colour = SWITCH(
    TRUE()
    , [AHT] <= 480, "#287D78"
    , "#BB663F"
)
```

**Output:** Text (hex colour).

### Service Level KPI Table Colour

Applies the same service-level threshold and colours as `Service Level KPI Colour`, for table visual formatting.

```dax
Service Level KPI Table Colour = SWITCH(
    TRUE()
    , Energy_Plus_Table[Service Level %] >= 0.75 , "#287D78"
    , "#BB663F"
 )
```

**Output:** Text (hex colour).

### Coonections Agent KPI Colour

Returns the target-met colour when connections reach 100 in the current filter context; an agent-level visual supplies the agent context.

```dax
Coonections Agent KPI Colour = SWITCH(
    TRUE()
    , SUM(Energy_Plus_Table[connection]) >= 100, "#287D78"
    , "#BB663F"
 )
```

**Output:** Text (hex colour).

### Connections Rate KPI Colour

Returns the target-met colour when the connection rate is at least 10%.

```dax
Connections Rate KPI Colour = SWITCH(
    TRUE()
    , Energy_Plus_Table[connection_rate] >= 0.10, "#287D78"
    , "#BB663F"
)
```

**Output:** Text (hex colour).

## 6. Duration display formatting

**Home table:** `Energy_Plus_Table`

### AHT Time Format

Displays average handling time as minutes and seconds; returns blank when AHT is zero or blank.

```dax
AHT Time Format = IF(
    [AHT],
 FORMAT( TIME(0, 0, [AHT] ), "nn:ss" ),
 BLANK())
```

**Output:** Text (minutes:seconds).

### ACW Time Format

Displays average after-call work as minutes and seconds; returns blank when ACW is zero or blank.

```dax
ACW Time Format = IF(
    [ACW],
 FORMAT( TIME(0, 0, [ACW] ), "nn:ss" ),
 BLANK())
```

**Output:** Text (minutes:seconds).

### AVG HOLD Time Format

Displays average hold time as minutes and seconds; returns blank when the numeric measure is zero or blank.

```dax
AVG HOLD Time Format = IF(
    [AVG Hold],
 FORMAT( TIME(0, 0, [AVG Hold] ), "nn:ss" ),
 BLANK())
```

**Output:** Text (minutes:seconds).

### Avg Talk Time Format

Displays average talk time as minutes and seconds; returns blank when the numeric measure is zero or blank.

```dax
Avg Talk Time Format = IF(
    [Avg Talk Time],
 FORMAT( TIME(0, 0, [Avg Talk Time] ), "nn:ss" ),
 BLANK())
```

**Output:** Text (minutes:seconds).

## 7. Report metadata

**Home table:** `_Measures`

### Report Name

Report title.

```dax
Report Name = "Energy Plus KPI Dashboard"
```

**Output:** Text.

### Report Owners

Label for the report ownership section.

```dax
Report Owners = "Report Owners"
```

**Output:** Text.

### Last review date

Recorded review date and version label, preserved as text.

```dax
Last review date = "01/08/2025 (v 0.01)"
```

**Output:** Text.

### Report created date

Recorded creation date and version label, preserved as text.

```dax
Report created date = "01/08/2025 (v 0.01)"
```

**Output:** Text.

### Report Business Owner

Identifies the business owner of the report.

```dax
Report Business Owner = "Contact Center Operations Team"
```

**Output:** Text.

### Report Develpoment Owner

Identifies the report development owner.

```dax
Report Develpoment Owner = "Evangelos Kitsoulis"
```

**Output:** Text.
