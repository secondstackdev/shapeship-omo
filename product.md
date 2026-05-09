# Product Vision: Pulse

## One Sentence

Pulse is a team health dashboard for engineering managers that surfaces burnout signals from existing tools (Slack, GitHub, Jira) without requiring manual check-ins.

## Who It's For

### Primary User: Engineering Manager (EM)
- **Who:** Leads a team of 5-15 engineers, responsible for team health and delivery
- **Trying to accomplish:** Keep team healthy, catch burnout early, retain talent
- **Frustrated by:** Burnout always surprises them, 1:1s feel reactive not proactive, team says "I'm fine" until they quit
- **Resorts to:** Gut feel, sporadic 1:1 conversations, occasional Glassdoor checks, post-exit interviews

### Secondary User: Individual Contributor (IC)
- **Who:** Software engineer who wants sustainable pace but doesn't want to complain
- **Trying to accomplish:** Do good work without burning out, signal when overwhelmed
- **Frustrated by:** No safe way to surface issues before they become crises
- **Resorts to:** Venting to peers, quiet quitting, or leaving without warning

### Tertiary User: VP of Engineering
- **Who:** Executive responsible for engineering org health across multiple teams
- **Trying to accomplish:** Spot systemic issues, compare team health, justify headcount
- **Frustrated by:** No visibility into team health until retention crisis hits
- **Resorts to:** Quarterly surveys, turnover metrics, anecdotal reports from EMs

## Full Potential

In 3-5 years, Pulse becomes the operating system for human-centered engineering management:

- **Integrated:** Connected to every tool teams use (Slack, GitHub, Jira, Zoom, Calendar) with privacy-preserving signal extraction
- **Predictive:** Identifies burnout risk 4-6 weeks before symptoms become visible
- **Actionable:** Suggests specific interventions calibrated to team context (not generic "have a 1:1" advice)
- **Industry Standard:** Every engineering team above 10 people uses Pulse or something like it
- **Proven ROI:** Companies using Pulse have 40% lower voluntary turnover and 25% higher productivity scores

## Core Differentiator

**Passive signal collection + privacy-preserving aggregation.** Unlike engagement surveys (manual, periodic, skewed) or monitoring tools (invasive, trust-destroying), Pulse reads signals that already exist in tools teams already use, then aggregates them in ways that protect individual privacy while surfacing team-level patterns.

## Competitive Landscape

| Competitor | Approach | Weakness |
|------------|----------|----------|
| **Culture Amp / Officevibe** | Periodic surveys | Manual, low response rate, recency bias |
| **GitPrime / Pluralsight Flow** | Git activity metrics | Individual-focused, surveillance feel, no health signal |
| **15Five** | Weekly check-ins | Manual, manager-dependent, becomes checkbox exercise |
| **Kona (Slack bot)** | Daily mood prompts | Interruptive, adoption drops after week 3 |
| **Homegrown spreadsheets** | Manager intuition | Not scalable, no cross-team visibility |

Nobody combines passive signal extraction with privacy-preserving aggregation focused specifically on burnout prediction.

## Riskiest Assumptions

1. **Signal validity:** Communication patterns in Slack/GitHub actually correlate with burnout (not just with busyness or focused work)
2. **Privacy trust:** Engineers will accept passive monitoring if aggregated and anonymized (history of "productivity tracking" tools is toxic)
3. **Actionability:** Managers can actually do something useful with the signal (dashboard without intervention path = expensive thermometer)
4. **Integration depth:** APIs provide enough signal without requiring impossible permissions (GitHub enterprise, Slack admin, etc.)
5. **Calibration:** Signal interpretation varies by team size, remote/hybrid, timezone distribution — one model won't fit all

## Strategic Context

- Post-pandemic remote work has made manager intuition less reliable
- "Great Resignation" in tech has made retention a C-suite priority
- Engineering productivity is notoriously hard to measure; health might be a better proxy
- Privacy regulations (GDPR, CCPA) make individual monitoring legally risky
- Burnout costs ~$190B/year in US healthcare spending — employer incentive is real
