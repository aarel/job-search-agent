# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Job search assistant built on Claude Code custom agents (`.claude/agents/`). Agents handle job alert parsing, normalization, and fit evaluation.

## User Profile Context

The agents are configured for this specific background:

**Experience:**
- ~9 years professional IT (2016-2025)
- 8 years US Army (Infantry Squad Leader) prior to IT
- BS Computer Science (Colorado State University-Global, Dec 2024)

**Technical Skills:**
- Backend development: C/C++, Oracle PL/SQL, C#/.NET, MSSQLServer
- DevSecOps: Python, shell scripting, CI/CD pipelines, Git
- Production ops: 24/7 incident response, Red Hat Linux, Windows
- Compliance: SOC 2/FCC audit documentation
- Cloud: AWS EC2, Flask API, MySQL

**Role Fit Tiers:**
- GOOD: DevOps, Integration Engineer, Release Engineer, SRE (mid), Technical Support (L3)
- MODERATE: Backend Developer (C#/.NET), Compliance/Security Analyst
- WEAK: Full-Stack (no frontend), Cloud Engineer (needs certs/IaC)

**Constraints:**
- Target compensation: ~$100k
- Prefers remote; open to hybrid
- Entry-level reclassification is a deal-breaker

## Verdict Definitions

| Verdict | Meaning | Next Action |
|---------|---------|-------------|
| **APPLY** | Claude sees potential fit | Get full JD for deep analysis |
| **REVIEW** | Can't tell from snippet alone (triage pass) | User decides if worth pulling JD |
| **CONDITIONAL** | Deep dive done, Claude uncertain | User reviews personally |
| **DO NOT APPLY** | Hard reject | Don't pursue |

## File Organization

```
sources/
├── alerts/                    # Formatted job alerts by board
│   ├── indeed/
│   ├── monster/
│   ├── job-leads/
│   └── ...
├── apply/                     # ✅ APPLY verdicts (Claude sees fit, get full JD)
├── review/                    # 🔍 REVIEW verdicts (triage pass, user decides)
├── conditional/               # ⚠️ CONDITIONAL verdicts (post-analysis, user review)
├── reject/                    # ❌ DO NOT APPLY verdicts
├── jds/                       # Full JDs (standardized template format)
│   ├── direct/                # JDs user found outside alerts
│   ├── pipeline/              # JDs pulled from Claude's APPLY recommendations
│   └── raw/                   # Archived raw JDs (pre-formatting reference)
└── analyzed/                  # Claude's analysis files

resume/                        # Resume PDF
scripts/                       # Watcher and utility scripts
```

**Naming convention:** `YYYYMMDD-Company-Role.txt`
- Single dash separators (no double underscores)
- Date is compact: `20251230` not `2025-12-30`

## Workflows

### Pipeline (Alert-driven)
```
Alert → job-alert-formatter → job-fit-filter → APPLY/REVIEW/CONDITIONAL/REJECT
                                                    ↓
                              User retrieves full JD (raw copy/paste)
                                                    ↓
                              job-jd-formatter → jds/pipeline/ (raw → jds/raw/)
                                                    ↓
                              job-jd-analyzer → analyzed/ → Interview prep
```

### Direct (User-found)
```
User finds JD elsewhere → pastes raw JD
                                    ↓
                    job-jd-formatter → jds/direct/ (raw → jds/raw/)
                                    ↓
            "fit check" → job-fit-filter → verdict
                 OR
            "analyze" → job-jd-analyzer → analyzed/ → Interview prep
```

## Agent Quick Reference

| Agent | Purpose | Input | Output |
|-------|---------|-------|--------|
| `job-alert-formatter` | Normalize raw alert dumps | Messy multi-job alerts | Clean postcards in `alerts/` |
| `job-jd-formatter` | Standardize full JDs | Raw copy/pasted JD | Template JD in `jds/` |
| `job-fit-filter` | Quick apply/reject decision | JD snippet or full JD | Verdict + reasoning |
| `job-jd-analyzer` | Deep analysis + interview prep | Full JD (post-APPLY) | Analysis in `analyzed/` |
| `job-feed-digest` | Summarize formatted alerts | Formatted alert file | Priority shortlist |

Use `job-jd-formatter` when you have raw JD text to standardize. Use `job-fit-filter` for quick APPLY/REJECT. Use `job-jd-analyzer` when already committed to pursuing.
