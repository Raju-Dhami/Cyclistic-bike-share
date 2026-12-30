# Cyclistic annual membership action plan

**Prepared by Raju Dhami for the Director of Marketing and Executive Team**

## Executive summary

Approve a feasibility check for a summer weekend trial at Navy Pier. After an eligible casual ride ends, show a one-time invitation to compare annual membership terms. Measure whether more accounts purchase a paid annual plan within 30 days than under the usual experience.

The immediate decision is whether the audience is large enough to run a fair test. Marketing should defer campaign spending until Product confirms account eligibility and Finance sets a cost limit.

## What the trip records tell us

| Business question             | Historical finding                                                                                                                                                | Decision implication                                                                     |
| ----------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| Who rides and for how long?   | Of 6,386,021 trips, 2,268,004 were casual (35.52%) and 4,118,017 were member trips. Median duration was 10.67 vs 8.47 minutes.                                    | Use the median for a typical ride. Trip counts cannot reveal how often one person rides. |
| When is demand highest?       | Daily casual starts rose 51.51% on weekends versus weekdays. Member starts fell 22.11%. Weekly peaks were Saturday at 3 p.m. and Tuesday at 5 p.m., respectively. | Test weekend afternoons. Weekdays still accounted for 62.36% of casual trips.            |
| How seasonal is demand?       | Summer accounted for 44.68% of casual trips and 36.10% of member trips. Casual volume peaked in July and member volume in August.                                 | Prepare in spring and compare groups during the same summer weeks.                       |
| Where do trips start and end? | Navy Pier led known casual origins with 50,590 starts. The leading casual pair ran from DuSable Lake Shore Dr & Monroe St to Navy Pier (4,100 trips).             | Use the origin ID. Trips arriving at Navy Pier do not count as departures there.         |
| Which bikes are used?         | Electric bikes accounted for 76.53% of casual trips and 70.35% of member trips.                                                                                   | Explain verified fees. Availability may influence bike choice.                           |

## First test for Marketing

Navy Pier led the five shortlisted origins in June, July and August. From 1 to 4 p.m. on 26 summer weekend days, it recorded 3,463 casual starts, or 133.19 per day. This makes it the strongest site for testing reach. Its conversion potential remains unknown.

## What would justify expansion

Compare paid sign-ups per assigned account against a randomized control group. Expand only if the increase is credible, the cost per additional member is acceptable and complaints stay within agreed limits. The historical file contains no campaign outcomes.

**Chicago / Divvy System Data / December 2025 through November 2026 / Fictional case study**

# Marketing priorities

**Three proposed tests for casual accounts / Run the first viable test before adding another**

## 1 Invite eligible accounts after a Navy Pier ride

Use the first casual trip starting at Navy Pier on Saturday or Sunday from 1 p.m. to before 4 p.m. Chicago time in June through August. After the ride ends, offer a single in-app link to annual plan terms. Keep the standard price unchanged so the test isolates the invitation.

Across the system, this window averaged 3,630 casual starts per summer weekend day. Noon to 3 p.m.

averaged 3,603. The windows overlap, so treat 1 to 4 p.m. as a practical choice. No evidence establishes an optimal conversion hour.

## 2 Explain electric bike charges at the point of use

In a separate trial, show eligible casual electric bike users across Chicago an itemized plan comparison in the digital receipt after their first qualifying summer trip. Compare it with the standard receipt. Product must verify what the plan includes and which charges still apply.

The 6.18 percentage point gap in electric bike use supports testing whether clearer terms help people decide. Avoid promising savings without verified prices and individual usage.

## 3 Follow up with returning casual accounts

If permitted account history becomes available, test one opted-in email within 24 hours of a second casual ride in 30 days across Chicago. Use a fresh cohort in late summer or early autumn. Link to a comparison based on current terms and keep the usual email experience for controls.

Autumn accounted for 696,251 casual trips (30.70%). That provides a reason to explore a later campaign. The two-ride threshold is a proposed eligibility rule. The trip file cannot identify how many accounts qualify or whether they are more willing to join.

## Impact versus effort

| Priority                | Potential value                          | Effort and feasibility                                      | Main risk                  |
| ----------------------- | ---------------------------------------- | ----------------------------------------------------------- | -------------------------- |
| 1 Post-ride invitation  | High local reach among shortlisted sites | Moderate if the app supports origin triggers and assignment | Too few distinct accounts  |
| 2 Electric bike receipt | Broad potential reach across the system  | Moderate with existing receipt tools and pricing review     | Confusion about fees       |
| 3 Return rider email    | Potentially relevant to repeat users     | High until consent and account history are available        | Selection bias and fatigue |

**Ratings reflect judgement about reach and delivery effort. None estimates sales or financial return.**

# Implementation roadmap

**Proposed planning period / April to June 2027 / First 90 days begin 1 April**

## Days 1 to 30 Confirm whether the pilot is viable

Marketing Analytics and Product should count distinct eligible accounts by site and week using approved internal data. Estimate baseline 30-day paid conversion among comparable accounts. Confirm that trip starts, account assignment and paid purchases can be linked.

Finance should define the smallest commercially worthwhile lift and the maximum cost per additional membership. Privacy and Marketing should confirm contact permissions, retention limits and the exact audience exclusions.

**Deliverable / Audience estimate, sample size, cost ceiling and a documented launch decision**

## Days 31 to 60 Build and verify the experience

Product and Engineering should configure a stable account split, one invitation per account and an event log. Marketing should prepare the invitation and a plan page with approved fees. Operations should verify station IDs, service availability and planned closures.

Analytics should test both paths with test accounts. Check the Chicago time boundary, repeat trips, failed delivery, refunds and the purchase link. Customer Support should prepare a response for pricing questions and a process to escalate complaints.

**Deliverable / Tested message, signed measurement plan, monitoring report and pause procedure**

## Days 61 to 90 Launch and monitor in June

Start on the first eligible June weekend only if the approval conditions hold. Product monitors delivery and assignment daily. Analytics reviews enrolment, missing purchases and customer complaints each week. Marketing keeps other membership offers out of both groups.

**Deliverable / Weekly operating review and an updated estimate of the final readout date**

## What happens after day 90

Continue enrolment through the agreed sample or the scheduled summer close, whichever comes first. Wait 30 days after the last assignment before reading conversion. An August close therefore moves the final conversion review into September. Review annual renewals separately once due.

## If Navy Pier alone is too small

Before launch, consider adding DuSable Lake Shore Dr & Monroe St (1,827 casual starts) and Shedd Aquarium (1,302) in the same historical window. Deduplicate accounts across sites, recalculate sample size and randomize within site. If reach is still insufficient, defer the test or redesign it.

# Campaign measurement

## Keep campaign outcomes separate from trip measures

Historical measures describe trips. For example, 2,268,004 casual trips divided by 6,386,021 total trips gives a 35.52% casual trip share. The campaign needs account, payment and cost records to measure the outcomes below. No historical conversion baseline is available in the trip file.

| Metric                         | Definition and calculation                                                                                                                                                         | Source and review                                                                     |
| ------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------- |
| Paid conversion                | For each group, divide unique accounts with a qualifying paid annual purchase within 30 days by all accounts assigned to that group. Multiply by 100.                              | Assignment and payment logs. Final after 30-day follow-up.                            |
| Conversion lift                | Subtract the control rate from the treatment rate. Report the difference in percentage points with a 95% confidence interval.                                                      | Experiment records and payments. Final readout.                                       |
| Incremental memberships        | Multiply the difference in rates expressed as proportions by the number assigned to treatment. This estimates extra memberships in the tested group.                               | Assignment and payment logs. Final readout.                                           |
| Acquisition cost               | Divide campaign cost by new paid annual members in treatment for gross cost. For incremental cost, divide extra campaign cost versus usual service by estimated extra memberships. | Finance ledger and purchase records. Monthly and final.                               |
| Engagement                     | Divide unique accounts opening the plan link by unique accounts receiving the invitation. Report as a percentage.<br><br>Track delivery separately.                                | App delivery and click events. Weekly.                                                |
| Return on marketing investment | Subtract incremental marketing cost from incremental contribution before marketing, then divide by incremental marketing cost and multiply by 100.                                 | Finance costs, revenue, refunds and service costs.<br><br>Quarterly and at 12 months. |
| Annual retention               | Divide members renewing by the end of the agreed grace period by all new members due to renew in that cohort.<br><br>Report by original group.                                     | Subscription and renewal records. Monthly as cohorts mature.                          |
| Guardrails                     | Track complaints and opt-outs per 1,000 assigned accounts by group. Monitor failed sends per attempt and missing account links per eligible event.                                 | Support, preference and event logs. Daily at launch, then weekly.                     |

## Financial reporting rules

Use comparable group sizes and the same observation period when estimating incremental contribution. Include displaced casual ride margin. Report incremental acquisition cost as undefined if estimated lift is zero or negative. Report return only when costs are positive and margin data are available.

# Experiment and decision rules

## Design a fair comparison

Enrol each eligible non-member account once, after its first qualifying casual trip ends. Require a permitted contact channel and a reliable purchase link. Exclude test accounts, active members and conflicting promotions before assignment. Keep the same assignment across all later trips.

Randomly allocate accounts equally within site and week. Control receives the usual experience. Treatment receives the same experience plus one invitation. Count each account once in its assigned group even if delivery fails or the account never opens the link.

## Agree on the decision before launch

The null hypothesis is equal 30-day conversion. The proposed effect is higher conversion with the invitation. Use a two-sided test of proportions at 5% significance and 80% power to plan sample size from baseline conversion and the smallest worthwhile lift. Lock the sample, end date, refund rules, cost limit and safety thresholds before enrolment.

Expand only if the 95% interval for lift lies above zero, the estimated lift meets the business threshold, incremental acquisition cost is within budget and guardrails hold. If uncertainty remains, report the result as inconclusive. Pause for consent failures, material customer harm or broken tracking.

## Risks and controls

| Risk                            | How the team should respond                                                                                                                                                   |
| ------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Selection and seasonality       | Compare concurrent groups. Limit conclusions to eligible accounts and tested weeks. Validate elsewhere before expanding.                                                      |
| Missing stations and long rides | Origin coverage was 79.56%. Both IDs were available for 66.84%. Keep unmatched trips in system totals. Use medians because 164,075 flagged durations remain.                  |
| Privacy and delivery            | Use pseudonymous account keys, restrict access and delete links on schedule. Honour opt-outs. Audit split balance and duplicate sends. Keep account data out of public files. |

## Case study conclusion

Cyclistic asked how to convert casual riders into annual members. Excel and Power Query reconciled 12 monthly files. PostgreSQL cleaning reduced 6,386,317 imported records to 6,386,021 trips. SQL comparisons and a five-page Power BI dashboard identified concentrated summer weekend demand. The next decision is whether enough eligible accounts exist to test Navy Pier and measure additional paid memberships before expanding.

**Sources / Project Charter v02, BQ1–6 • Analyze Report v02, pp. 1–6 • Share Brief, pp. 1–2 • Power BI reconciliation log**