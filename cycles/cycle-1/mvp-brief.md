# MVP Brief: Pulse

## MVP Description

A single-page dashboard for one engineering manager that shows:
1. **Signal collection:** OAuth integration with Slack and GitHub for one team
2. **Signal processing:** Simple aggregation of message frequency, PR velocity, and after-hours activity
3. **Health indicator:** A single "team pulse" score (green/yellow/red) with week-over-week trend
4. **Alert:** Email notification when the score shifts from green to yellow

**What's in:** One EM, one team (5-10 people), two data sources (Slack + GitHub), one signal (aggregated team activity pattern), one notification (threshold alert)

## What's Explicitly NOT in v1

- ❌ Multiple teams or cross-team comparison
- ❌ Individual-level dashboards (privacy risk, trust destruction)
- ❌ Jira/Zoom/Calendar integrations (more data sources)
- ❌ Predictive models or burnout risk scoring (requires more data than v1 will have)
- ❌ Recommended actions or intervention suggestions
- ❌ Historical trends beyond 4 weeks
- ❌ EM-to-IC feedback loop (engineers don't see Pulse in v1)
- ❌ Mobile app or Slack bot interface
- ❌ Admin controls or role-based access
- ❌ Custom metrics or manager-defined thresholds

## Riskiest Assumption Being Validated

**Signal validity:** Do communication patterns in Slack + GitHub correlate with team health in a way that's visible to managers within 2-4 weeks?

## Success Criteria

- **Technical:** Dashboard renders within 3 seconds, processes 7 days of data in <30 seconds
- **Adoption:** Manager checks dashboard at least 3x/week for 2 consecutive weeks
- **Signal:** Dashboard produces at least one "yellow" or "red" signal in first month (proves it detects variation)
- **Trust:** Zero complaints from team members about surveillance (measured via optional anonymous pulse check)
- **Retention:** Manager still using Pulse after 6 weeks (proves ongoing value, not just novelty)

## Why This is the Right First Slice

It tests the core value proposition (passive signal → health insight) with minimal surface area:
- One integration type proves the technical approach scales
- One team removes multi-tenant complexity
- Aggregated signal tests privacy acceptance without individual exposure
- Simple threshold alert tests actionability without building full recommendation engine
- 6-week appetite fits standard Shape Up big batch
