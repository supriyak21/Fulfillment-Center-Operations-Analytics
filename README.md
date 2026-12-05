# Fulfillment Center Operations Dashboard

Amazon QuickSight dashboard tracking on-time delivery and shipment volume across 5 fulfillment centers and 4 carriers, built on Amazon S3 and Athena with synthetic data (120K shipments, May to October 2026).

## Problem
Sites reported on-time performance from separate spreadsheets with different definitions, so leadership saw conflicting numbers. Operations needed one trusted view to find late-delivery drivers by site and carrier.

## Architecture
```
S3 (raw CSVs) → Athena views (clean + KPI logic) → SPICE (daily 6 AM ET refresh) → QuickSight dashboard
```

## What I Built
- **Data model:** Athena views that remove 901 duplicate loader records, convert UTC timestamps to each site's local date, and flag shipments due for on-time measurement.
- **Metric definition:** On-time rate = delivered by promised date ÷ shipments due; lost shipments count as late. Every metric reconciled to Athena before release.
- **Legacy reconciliation:** explained why a site Excel tracker showed 97.6% versus 89%: a hidden one-day grace period, excluded lost shipments, duplicates, and a hardcoded value.
- **Dashboard:** Executive Overview (KPIs with week-over-week change, site trend, region drill-down, carrier table) and Site Detail (daily trends, late shipment list), with site and carrier filters.
- **Operations:** daily SPICE refresh before stakeholders log in, refresh failure emails, and an alert when on-time drops below 85%.

![Executive Overview](Dashboard_screenshot/executive_overview.png)
![Site Detail](Dashboard_screenshot/site_details.png)

## Key Findings
- In-house fleet delivered 90.6% on time versus 67.0% for USPS, a 24-point carrier gap.
- A mid-July volume spike pulled network on-time below 50% for a week.
- DAL1 dropped to about 75% in August while other sites held near 88%.

## Tools
- Amazon S3, Athena (SQL), SPICE, QuickSight, Python, Excel
