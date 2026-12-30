# Customer Support Tickets Analysis (SQL)

## Overview
Analysis of 8,469 customer support tickets from a Kaggle dataset, using SQL Server and Power BI. I validated the data, looked for patterns in ticket volume, resolution time and customer satisfaction, and examined whether faster resolution leads to higher satisfaction.

**Questions**
1. Is the data clean enough to analyze?
2. Do ticket volume, resolution time or satisfaction differ by priority, type, channel, subject, product, age or gender?
3. Do customers rate tickets higher when they are resolved faster?

## Key findings
1. **Data quality issue:** 1,365 of the 2,769 closed tickets (49%) have a first response timestamp after the resolution timestamp. I excluded them from all time analysis, which left 1,404 tickets.
2. **Missing values follow ticket status:** 5,700 tickets (67.3%) have no resolution or rating. These are all 2,819 Open and all 2,881 Pending Customer Response tickets. Only the 2,769 Closed tickets (32.7%) have both. All 2,819 tickets with no first response are Open. I left the missing values as NULL rather than filling them in.
3. **Even status split:** Closed / Pending / Open are 32.7% / 34.0% / 33.3%, which suggests the dataset is synthetic.
4. **Ticket volume:** Priority, type, status and gender are each split fairly evenly (largest group 4-8% above the smallest). No product, product-type combination or age group stands out once band widths are accounted for.
5. **Resolution time:** Average hours from first response to resolution differ between the fastest and slowest group by 9% (channel), 13% (priority), 16% (type) and 29% (subject). No group is clearly faster or slower. Subject has the widest gap but only 68-108 tickets per group.
6. **Satisfaction:** Average ratings are about 3.0 in every segment. Gaps between the highest and lowest group are under 0.15 points for type, channel, priority, age and gender. Product shows 0.68 points, but with only 47-83 ratings each, that is within what chance produces.
7. **Speed vs. satisfaction:** No relationship found, overall (0.124-point gap across resolution-time buckets) or within any priority level.

## Recommendations
*If this were real support data:*
1. Investigate why about half of closed tickets have a first response after the resolution time (likely a logging or time zone issue). Resolution-time metrics can't be trusted until it's fixed.
2. Review the 2,819 Open tickets with no first response recorded.
3. Ratings exist only for Closed tickets (32.7%), so satisfaction is measured on about a third of the data. Collect ratings for more tickets, and record a ticket-created timestamp so total resolution time can be measured, not just first response to resolution. No field in this dataset explained why ratings differ.

## Limitations
- The dataset appears synthetic, so findings describe this dataset, not a real company.
- The resolution interval starts at first response and can include time waiting on the customer, so it can't separate team speed from customer delay.
- Counts are tickets, not customers.
- Some subgroups are small. No statistical tests were run.
- Satisfaction ratings exist only for Closed tickets (32.7%).
- Resolution-time results use 1,404 tickets (16.6% of the dataset) after exclusions.

## Files
Run in this order:

| File | What it covers |
|---|---|
| Customer Project - Data validation.sql | Import check, duplicates, missing values, value ranges, impossible timestamps |
| Customer Project.sql | Volume, resolution time, satisfaction by segment, speed vs. satisfaction |
| Customer Support - Power BI.pdf | Visualizations, resolution time, average satisfaction, priority |

## Skills demonstrated
- Data validation and cleaning decisions explained in comments
- CTEs, CASE bucketing, conditional aggregation, date arithmetic with `datediff`
- Reporting sample sizes and ranges, including "no meaningful difference" results
- Power BI

## Source
**Link:** https://www.kaggle.com/datasets/suraj520/customer-support-ticket-dataset
**License:** CC0: Public Domain
