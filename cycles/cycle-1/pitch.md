# Pitch: Pulse — Team Health Dashboard v1

## Problem

An engineering manager is three weeks into a sprint. Two engineers have been quiet in standup. PR velocity dropped 30%. One engineer pushed code at 2am last Tuesday. The manager has no systematic way to notice these patterns or know whether they signal a problem. They discover the team is burned out when someone resigns — always too late to intervene.

**Struggling moment:** It's Thursday afternoon. The EM is prepping for 1:1s tomorrow and realizes they have no idea how anyone is actually doing. They ask "how are you feeling?" and get "fine." They know it's not fine but have no signal to dig deeper. They feel like they're managing blind.

## Appetite

6 weeks (big batch)

## Solution

**Pulse** surfaces team health signals by passively reading patterns from tools the team already uses, then aggregating them into a privacy-preserving dashboard.

### Key Elements

1. **OAuth Integrations** — One-click connect to Slack and GitHub. Reads message frequency, reaction patterns, PR open/close velocity, review turnaround time, and after-hours commit patterns. No individual tracking — all signals aggregated at team level.

2. **Team Pulse Score** — A single 0-100 score calculated from 4 signals:
   - Communication rhythm (message volume variance vs baseline)
   - Code velocity (PR throughput vs baseline)
   - After-hours activity (commits/ messages outside work hours)
   - Responsiveness (reply latency, review turnaround)
   
   Score shifts weekly. Baseline established from first 2 weeks of data.

3. **Trend Dashboard** — Simple line chart showing pulse score over 4 weeks. Color-coded: green (>70), yellow (40-70), red (<40). Manager sees at a glance whether team health is improving, stable, or degrading.

4. **Threshold Alerts** — Email notification when pulse score drops from green to yellow, or yellow to red. Includes brief context: "Communication rhythm down 35% this week. Review turnaround increased 2x."

5. **Team Baseline Setup** — Manager configures team members (Slack handles + GitHub usernames), working hours, and timezone. Used for signal normalization and after-hours detection.

## MVP Rationale

This pitch intentionally constrains the full Pulse vision to its minimum viable expression:

- **One manager, one team** removes multi-tenant complexity and lets us focus on signal quality
- **Two data sources** (Slack + GitHub) covers 80% of signal value with 20% of integration effort
- **Aggregated signal only** tests whether privacy-preserving monitoring is acceptable before building individual views
- **Threshold alerts** test actionability with the simplest possible intervention ("notice and check in")
- **6-week appetite** forces hard cuts — no predictive models, no recommendations, no mobile app

## Cycle 2 Seeds

What we deliberately push to the next cycle:
- **Jira integration** — Sprint velocity, ticket carryover as additional signals
- **Predictive scoring** — Burnout risk prediction with 2-4 week lookahead (needs 8+ weeks of data)
- **Individual opt-in views** — Let engineers see their own signals (builds trust, increases buy-in)
- **Intervention suggestions** — "Team communication dropped, consider async standup experiment"
- **Multi-team view** — VP-level dashboard comparing team health across org

## Rabbit Holes

- **Signal normalization across teams** — Different teams have different baselines. A quiet team isn't necessarily a burned-out team. We could spend 6 weeks just on calibration logic.
  - *Mitigation:* Hard-code simple normalization (z-score within team) for v1. No cross-team comparison.
  
- **Privacy engineering** — Engineers may react negatively to any form of monitoring. One viral tweet about "surveillance dashboard" kills the product.
  - *Mitigation:* Aggressive aggregation (team-level only), transparent data usage, no storage of message content, optional team opt-in flow.
  
- **OAuth scope creep** — Slack/GitHub OAuth permissions are granular and confusing. We might ask for too much and scare admins, or too little and get useless data.
  - *Mitigation:* Request minimal read-only scopes. Document exactly what we read and why.

## No-Gos

- ❌ Individual-level dashboards or scores (privacy red line)
- ❌ Message content storage or NLP analysis (reads metadata only)
- ❌ Predictive models or ML (not enough data in v1)
- ❌ Real-time updates (daily batch is fine)
- ❌ Mobile app or PWA (desktop web only)
- ❌ Self-hosting option (SaaS only)
- ❌ Third-party integrations beyond Slack + GitHub
- ❌ Custom metric builder (4 fixed signals only)

## Test Scenarios

1. **TS1:** Manager connects Slack + GitHub. Within 24 hours, dashboard shows first pulse score. → Score renders. Baseline established.

2. **TS2:** Team has normal week. Pulse score stays green. → No false alerts. Manager trusts green signal.

3. **TS3:** Two engineers go quiet in Slack, PR velocity drops, after-hours commits increase. Pulse score shifts yellow. → Alert fires. Context is actionable.

4. **TS4:** Manager receives yellow alert. Checks dashboard. Sees which signals changed and by how much. → Manager has enough context to act (e.g., check in with team).

5. **TS5:** Team member asks manager "what is Pulse?" Manager can explain in one sentence without sounding creepy. → Privacy framing is clear and acceptable.

6. **TS6:** Manager hasn't opened dashboard in 5 days. Receives weekly summary email. → Pulse stays top-of-mind without being intrusive.

## Architecture Decisions

| Question | Decision | Rationale |
|----------|----------|-----------|
| Frontend framework | React + TypeScript + Tailwind | Team expertise, rapid iteration |
| Backend | Node.js + Express + PostgreSQL | Familiar stack, OAuth libraries mature |
| Data processing | Daily batch job (node-cron) | Real-time unnecessary, simpler ops |
| Signal storage | Aggregate metrics only, raw data discarded | Privacy. No message content stored. |
| Authentication | OAuth 2.0 (Slack + GitHub) | Standard, user-trusted flow |
| Hosting | Vercel (frontend) + Railway (backend + DB) | Fast deploy, managed Postgres |

## Scopes

1. **[pulse-auth]:** OAuth integrations + team setup (1.5 weeks)
2. **[pulse-signals]:** Signal extraction + aggregation pipeline (2 weeks)
3. **[pulse-dashboard]:** Dashboard UI + trend visualization (1.5 weeks)
4. **[pulse-alerts]:** Threshold detection + email notifications (1 week)

## Success Criteria

- Manager connects tools and sees first score within 10 minutes
- Dashboard updates daily without manual intervention
- Alert fires within 48 hours of threshold breach
- Zero team member complaints about surveillance in first month
- Manager checks dashboard 3+ times/week for 2+ consecutive weeks
