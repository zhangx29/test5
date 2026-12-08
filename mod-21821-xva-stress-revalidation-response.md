# MOD-21821 XVA stress testing (LiTES): revalidation query response plan

Response pack (Claude Sheet): https://claude.ai/artifact/CwYLtaBTDyDtxkSk4UUCQ7
As of 2026-12-07. Source: photos of "21821 Revalidation Query Log" (MD Xuping Zhang; MV items opened 2026-12-03). The responses are drafts. Text in [brackets] still needs MD confirmation.

## Scope
- 23 items. Model Documentation has 14 (MD-01–14), Conceptual Soundness has 6 (CS-01–04, 06, 07; the log has no #5, so ask MV whether one is missing), and MV Recommended Tests has 3 (T-01 zero vs swap limitation, T-02 shock ladder, T-03 replication).
- By priority: 10 High, 5 Medium, 5 Low, plus the 3 tests.

## Key themes
- A Risk-Factor Shock Implementation Matrix answers the per-risk-factor design questions in 9 items: MD-06, MD-01, MD-12, MD-14, CS-01, CS-03, CS-04, CS-06, CS-07. Build it first.
- Three limitations carried over from the last revalidation need current-portfolio numbers:
  - MRST shocks are specified on zero rates but LiTES applies them to swap rates (T-01). A possible fix is to convert the shocks to par-equivalent shocks before ingestion.
  - Commodity curves are shocked through the base curve only (CS-06). The long-dated gas book makes this more relevant than before.
  - Dependent parameters other than IR vol are held at base after the shock (CS-01).
- Scenario coverage is the main escalation risk even though MV rated it Low (CS-02). 35 scenarios were implemented last time (26 IR-only + 9 comprehensive). The document now covers 12. Get MRST's written confirmation and run a dominance test on any scenario that is not implemented.
- "MRST scenarios are valid" moves to an upstream dependency (MD-11). Assumptions A1–A9 replace it: shock basis, tenor mapping, instantaneous/static, held parameters, commodity, fallback, floors, model domain, credit/PD.
- The IR-vol recalibration enhancement must read the same in MD-06, MD-10, MD-14 and CS-01.
- The quantitative evidence is layered: T-03 replication, then the MD-07 benchmark (B1 stressed MtM, B2 independent EE/CVA, B3 delta-gamma), then MD-08 historical-episode replay in place of backtesting.

## Plan (proposed dates)
- WS0: align with MV by 2026-12-18 on thresholds, sample, benchmark independence, ladder levels and T-01 set-up.
- WS3 replication and WS2 matrix: 2027-01-29.
- WS4 (T-01): 2027-02-05.
- WS5 sensitivities, WS6 coverage/commodity and CS-01 impact: 2027-02-12.
- WS7 benchmark and WS8 outcomes analysis: 2027-02-26.
- Resubmission: 2027-03-05.

## Regulatory context used in MD-03
- OSFI E-23 is final (11 Sep 2025) and effective 1 May 2027.
- BCBS Guidelines for counterparty credit risk management were published Dec 2024.
- OSFI CAR 2027 is effective Nov 2026 / Jan 2027.
- OSFI E-18 (2009) is unchanged.
- CDOR ceased in June 2024; check that the CORRA mapping is in place.
