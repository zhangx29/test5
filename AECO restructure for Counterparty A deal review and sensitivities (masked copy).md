# AECO restructure for Counterparty A: deal review and sensitivities (masked copy)

Dec 1, 2026 · XVA desk

Masked copy. The client is Counterparty A, its acquisition target Company B, its controlling shareholder the Sponsor, and the dealer the Bank. People, internal systems and internal rating grades are replaced; grades are shown as rating-agency equivalents.

## Bottom line

This is a \~C$72–75mm loan to Counterparty A written as AECO derivatives. The Bank pays C$60mm cash and forgives \~C$12mm of in-the-money MTM now, and is repaid mostly in 2030–31 through above-market swaps and the calls Counterparty A sells to the Bank.

- **Day 1:** the Bank's receivable on Counterparty A goes from \~C$16mm to \~C$80–92mm with no market move, and stays near that level until 2030.
- **"Locking in":** the swap price holds only below the call strikes. In 2027–29 Counterparty A sells 2.4–2.7× more calls than swaps, so above the strikes every $1 rise in AECO costs it another C$32–39mm a year, on top of its physical gas bill.
- **If AECO drops $1:** current exposure rises to \~C$234–258mm and 95% PFE to \~C$299–345mm, 78–90% of the US$275mm (\~C$385mm) line. Incremental XVA goes from C$5.05mm to \~C$12–14mm, lifetime RWA roughly doubles, and ROE falls to \~0.45× base.
- **If Counterparty A drops to BB+ (internal):** the CVA capital risk weight jumps from 3% to 7% (investment grade to high yield) and the CVA curve widens. Incremental XVA rises \~C$2.3mm, lifetime RWA \~1.7×, ROE \~0.58× base. With AECO −$1 on top, the unhedged XVA hit (\~C$12.8mm) exceeds the deal's C$10.95mm net revenue.
- **Check before approving:** the C$170mm lifetime RWA (a rough rebuild gives \~C$510mm RWA-years, which would put ROE nearer 11–14% than 33%); whether the hedges stay secured past the credit facility's Dec 2030 maturity; the internal BBB− against public ratings of B+/BB−; and the \~C$13mm of the C$16mm revenue that sits in unobservable long-dated AECO vol.

Figures come from an approximation model calibrated to the email's own numbers (C$33mm, C$42mm, C$16mm, C$5.05mm). Treat levels as indicative and the base-to-scenario ratios as the robust output; the XVA engine runs described below replace them.

## Draft answers to the approver's questions

1. **What is a swap; is this "locking in"?** No, it isn't. Counterparty A pays fixed on the swaps and sells the Bank calls on the same volume (2030–31) or more (2027–29). Its cost is fixed only below the strike; above it Counterparty A pays market less $0.50 in 2030–31, and in 2027–29 the extra 88–106k GJ/d of calls leave it worse off than unhedged on that volume. The calls are there to fund the deferral (see What Counterparty A is and isn't locking in).
2. **What does the client gain from consolidating?** Liquidity and one negotiation instead of five. Counterparty A avoids paying \~C$75mm of 2027–28 hedge losses now and repays it in 2030–31 through one counterparty, ahead of closing its acquisition of Company B in early 2027. The other dealers are paid out with the Bank's C$60mm, so the Bank takes on the term credit they shed; ask Counterparty A why it needs the cash now and how it will account for it.
3. **Who underwrites the credit risk?** Credit has not approved the larger line yet; the email seeks it in parallel. Credit Risk owns the line, the internal rating and house-limit capacity. The XVA desk prices CVA but cannot hedge default (no CDS, no bonds), so the default risk stays with the Bank through the CVA reserve and capital. Who to bring in is listed near the end.
4. **Equity hedges, inside information, client clearance?** Listed options on Counterparty A are a weak hedge: 6-month tenor against a 5-year exposure, a thin float (the Sponsor holds a majority, more after the acquisition), no CVA capital relief (only CDS-type hedges count under OSFI CAR ch.8), and their own market-risk capital. As a lender the Bank holds private information on Counterparty A, and a pending M&A deal often puts the name on a restricted list, so Compliance must clear any trading; client consent does not fix that. A rating trigger, an exposure cap or a sell-down protects better.
5. **When is the trade?** The email doesn't say. CAL27 starts in a month, and credit approval and the house-limit check are still open. Suggest the call tomorrow and no execution before credit approval and the XVA engine sensitivity runs.
6. **ROE sensitivity.** AECO −$1: ROE \~0.45× base (33% → \~15%) from higher lifetime RWA, plus a C$7–9mm XVA loss if CVA's AECO delta is unhedged. Downgrade to BB+: \~0.58× (→ \~19%), plus \~C$2.3mm of XVA loss that can't be hedged. Both: \~0.27× (→ \~9%). The 33% base needs checking first (call-out 5). Full numbers are under Sensitivities, and the method under How to run AECO −$1 and the downgrade through the XVA engine.

## The deal in numbers

The Bank hands Counterparty A \~C$72mm of value today and takes back \~C$76mm of off-market positions at the marks credited to Counterparty A; all the email's figures reconcile to the volume table.

| Leg (present value, C$mm) | Rebuilt | Email | Note |
| --- | --- | --- | --- |
| Cash paid to Counterparty A | 60.0 | 60 | used to cut MTM owed to other dealers |
| Write-down of the Bank's existing swaps | 12.4 | \~15 | 2027–29 swaps go from +15.9 to +3.5 in the Bank's favour |
| **Value to Counterparty A** | **72.4** | **\~75** |  |
| Above-market 2030–31 swaps | 33.6 | 33 | 38.3 undiscounted |
| Calls Counterparty A sells to the Bank, as credited | 42.0 | 42 | implies \~20% long-dated vol (21% flat) |
| **Value to the Bank at credited marks** | **75.6** | **75** |  |
| Calls at the desk mark implied by C$16mm gross revenue | \~54.8 | – | \~23% vol at 4 years; \~C$4.4mm per vol point |

**Resulting position of the Bank**

|  | CAL27 | CAL28 | CAL29 | CAL30 | CAL31 |
| --- | --- | --- | --- | --- | --- |
| Swaps the Bank sells (GJ/d) | 62,000 | 62,000 | 64,000 | 180,000 | 215,000 |
| Swap price (C$/GJ) | 2.00 | 2.25 | 2.50 | 2.75 | 3.00 |
| Current market (C$/GJ) | 1.875 | 2.25 | 2.465 | 2.573 | 2.66 |
| Calls the Bank buys (GJ/d) | 150,000 | 150,000 | 170,000 | 180,000 | 215,000 |
| Call strike (C$/GJ) | 2.50 | 2.75 | 3.00 | 3.25 | 3.50 |
| The Bank's net position above the strike | long 88k GJ/d | long 88k GJ/d | long 106k GJ/d | flat | flat |

For 2030–31, short swap plus long call at a strike $0.50 above the swap price is the same as the Bank owning a put at the strike and paying $0.50/GJ. Two-thirds of the swap volume (144mm of 213mm GJ) settles in 2030–31.

The C$400mm notional in the email covers 2030–31 swaps only. All swaps come to C$571mm at the fixed prices; the calls cover 316mm GJ, C$962mm at the strikes.

## What Counterparty A is and isn't locking in

Counterparty A's gas cost is fixed only below the strikes. A buyer's hedge should pay it when AECO rises; this package does so only in 2030–31 and only up to the strike, while in 2027–29 Counterparty A pays the Bank at both low and high prices.

**Counterparty A's net receipts from the package (C$mm a year; negative = it pays the Bank)**

| AECO (C$/GJ) | 2027 | 2028 | 2029 | 2030 | 2031 |
| --- | --- | --- | --- | --- | --- |
| 1.00 | −22.6 | −28.3 | −35.0 | −115.0 | −156.9 |
| 2.00 | 0.0 | −5.7 | −11.7 | −49.3 | −78.5 |
| 3.00 | −4.7 | +3.3 | +11.7 | +16.4 | 0.0 |
| 4.00 | −36.9 | −28.8 | −27.0 | +32.9 | +39.2 |
| 5.00 | −69.0 | −61.0 | −65.7 | +32.9 | +39.2 |
| 6.00 | −101.1 | −93.1 | −104.4 | +32.9 | +39.2 |

Flat annual prices, before discounting; physical gas purchases not included.

- **2030–31:** a capped hedge. Counterparty A's cost is the swap price up to the strike, then market less $0.50/GJ.
- **2027–29:** above the strike Counterparty A is net short 88–106k GJ/d through the Bank, on top of its own gas purchases. It starts paying the Bank above \~$2.85 (2027), \~$3.10 (2028) and \~$3.30 (2029).
- **What the calls buy:** the deferral. Counterparty A is credited C$42mm for options that, on the email's own figures, the desk marks at \~C$55mm (implied, to confirm).

## Exposure and the line

&#91;embedded content: Approximation model, 40,000 paths, monthly from Dec 2026 to Jan 2032; vols implied by the email's C$16mm gross revenue\]

Flat-price stresses add what the profile can't: with the whole 2027–31 strip at $1.50, $1.00, $0.50 or zero, the Bank's MTM would be C$229mm, C$321mm, C$417mm or C$513mm. Current exposure alone crosses the \~C$385mm line at a flat \~$0.60–0.70. PFE here is our model's 95% quantile, matching the Bank's convention; the line itself is measured in the Bank's CCR engine.

## Call-outs for the approval

The first five decide whether the deal is approvable as drafted; the rest shape conditions and pricing.

1. **Credit first, commodity second.** \~C$72–75mm of value leaves the Bank on day 1, and 73% of expected settlements under today's curve come back in 2030–31. Approve it as a term loan to a sponsor-owned producer (tenor, repayment, covenants). Counterparty A receives C$60mm of cash through derivatives, so check whether the structured-transaction or reputational review applies, and how it will account for and disclose the cash.
2. **Security may not reach the repayment years.** Counterparty A's credit facility now matures Dec 31, 2030 (its latest quarterly results); the deal runs to Dec 2031, and 2031 carries \~C$47mm of expected settlements. Confirm in the credit agreement that hedge obligations stay secured through maturity or refinancing, whether the Bank must remain a lender, and that sold calls beyond the swap volumes and a 5-year+ tenor count as permitted secured hedging. Anything outside it is unsecured, which changes the CVA LGD and the line.
3. **The internal BBB− sits well above the public ratings.** The latest agency rating found was B+ (2025, on watch for a one-notch upgrade), roughly BB− to B+ on the Bank's scale. So a downgrade to BB+ is not a tail case; it would still sit above the agencies. Counterparty A is sponsor-controlled and its debt is all bank debt since its notes were redeemed in Dec 2025. Ask Credit for the internal rating rationale and the current agency ratings; the business case also leans on an upgrade to BBB (internal).
4. **AECO −$1 is not a tail either.** It puts CAL27 at $0.88 and CAL30–31 at \~$1.60/GJ. AECO 5A averaged C$0.60/GJ in Q3 2025 and C$0.65 in Q3 2024, and C$1.74/GJ over 2025 ([AER](https://www.aer.ca/node/2770)). After −$1, 95% PFE uses 78–90% of the line; a flat $0.50 curve takes current exposure to \~C$417mm, over it. The email's "C$350mm below $1" is a deterministic stress (we get C$321mm at $1 flat), not a PFE percentile.
5. **ROE rests on a lifetime RWA that looks light.** 6.4% = C$10.95mm / C$170mm, which gives the 33%. Our rebuild (SA-CCR EAD, F-IRB at PD 0.30% and LGD 40%, standalone BA-CVA) gives spot RWA \~C$169mm and lifetime \~C$510mm RWA-years, 3.0× spot; soft inputs (PD 0.15%, LGD 25%, half the BA-CVA) still give C$234mm. Either C$170mm is a spot figure or the XVA engine's lifetime profile is too short: check lifetime ÷ spot RWA, which should show \~3 years here. At C$400–510mm, ROE is \~11–14%.
6. **Most of the revenue is a vol mark.** The C$42mm credited for the calls implies \~20% vol on long-dated AECO; C$16mm gross revenue reconciles only if the desk marks them at \~C$55mm (\~23% at 4 years). That puts \~C$13mm of the C$16mm in vol spread, at \~C$4.4mm per vol point. Product Control should confirm the IPV source for 2029–31 AECO vol and forwards, Level 3 status and day-one P&L deferral, and reserves for 215k GJ/d in 2031.
7. **XVA of C$5.05mm is plausible; ask what is inside it.** We reproduce it with a \~110bp proxy spread at 60% LGD plus 50bp FVA, or \~170bp at a 40% secured LGD. Ask for the CVA/FVA split, the LGD, the proxy curve, and whether it is incremental to Counterparty A's (and Company B's) existing netting sets. Each 10bp of CVA spread or funding moves it \~C$0.33mm.
8. **Company B changes the netting picture.** The US$55mm "increase versus combined lines" assumes the acquisition closes, expected in early 2027 after shareholder, court and competition approvals. Until Company B's trades are novated or the companies amalgamate, they are a separate netting set and utilization must add both. Company B also buys gas for SAGD, so check its AECO hedges with the Bank.
9. **2030–31 volumes depend on Counterparty A's growth plan.** At a rough 1.2–1.5 GJ of gas per barrel (steam-oil ratio \~3), today's thermal output uses \~115–145k GJ/d; the 2031 growth plan plus Company B needs \~200–250k. If expansions slip, the excess of 180–215k GJ/d is a financial short with no gas use behind it, and low AECO then hurts Counterparty A without an offset. Ask for its gas-purchase forecast and hedge-ratio limits.
10. **Wrong-way risk is mild but runs both ways.** Low AECO raises the Bank's exposure but cuts Counterparty A's gas bill on the volumes it uses. The adverse paths are over-hedging (point 9), an oil-and-gas crash like 2020, and high AECO in 2027–29, when the Bank's net long calls pay just as Counterparty A's costs rise.

## Sensitivities: AECO −$1 and a downgrade to BB+

A $1 drop in AECO roughly doubles the deal's risk and halves its ROE; a downgrade to BB+ costs less in XVA but more than doubles CVA capital, and both together wipe out the net revenue if left unhedged.

| Scenario (shock applied the day after trading) | MTM today (C$mm) | Peak 95% PFE (C$mm) | Incremental XVA (C$mm) | XVA change (C$mm) | Spot RWA (C$mm) | Lifetime RWA (C$mm-years) | ROE, capital only |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Base, BBB− (internal) | 92 | 212 | 5.05 | – | 169 | 510 | 33% |
| AECO −$0.50 | 153 | 251 | 8.2 | +3.2 | 283 | 770 | 22% |
| AECO −$1, % vols unchanged | 234 | 299 | 12.3 | +7.3 | 422 | 1,095 | 15% |
| AECO −$1, $ vols unchanged | 258 | 345 | 13.7 | +8.6 | 461 | 1,189 | 14% |
| AECO +$1 | 52 | 140 | 2.0 | −3.1 | 107 | 258 | 65% |
| Downgrade to BB+ | 92 | 212 | 7.3 | +2.3 | 299 | 875 | 19% |
| AECO −$1 and BB+ | 234 | 299 | 17.8 | +12.8 | 744 | 1,885 | 9% |
| Calls at the credited vol (C$42mm) | 79 | 194 | 4.4 | −0.7 | 148 | 459 | 37% |
| Higher reference vol (calls C$69mm) | 106 | 230 | 5.8 | +0.7 | 193 | 565 | 30% |

The line is US$275mm, \~C$385mm at 1.40 (the email says \~C$400mm). Before the deal, Counterparty A's book shows MTM C$16mm, peak 95% PFE C$24mm and XVA C$0.3mm.

- **ROE column:** 33% × 510 / the scenario's lifetime RWA, holding net revenue at C$10.95mm. Apply the ratio to whatever base ROE survives call-out 5, not the 33% itself.
- **If the XVA change is left unhedged** it also comes off revenue: AECO −$1 leaves C$2.3–3.7mm (ROE \~3–5%), the downgrade leaves C$8.7mm (\~15%), and both together turn the deal negative. The AECO part is hedgeable (XVA delta today \~C$52k per cent of AECO); the spread part is not.
- **If AECO were already $1 lower at pricing,** the XVA charge would be C$12–14mm against C$16mm of gross revenue.
- **% or $ vols:** −$1 cuts the forwards by 38–53%. Engines usually keep % vols, which shrinks dollar volatility; holding dollar volatility gives the conservative bracket. AECO % vols tend to rise when prices fall.
- **Downgrade inputs (replace with the Bank's):** CVA spread ×1.7 (\~110 to \~190bp), PD 0.30% to 0.45%, CVA capital risk weight 3% to 7% for energy ([OSFI CAR 2027 ch.8, ¶17 and ¶66](https://www.osfi-bsif.gc.ca/sites/default/files/documents/2027-car-nfp-ch8-en.pdf)), house limit re-tested at BB+.

## Why a delta won't do

&#91;embedded content: Approximation model, 40,000 paths with common random numbers; delta and gamma from ±$0.05 and ±$0.10 bumps\]

The curve bends because the calls stop offsetting the swaps as AECO falls: the Bank's MTM moves \~C$96mm per $1 at today's curve but \~C$175mm per $1 around −$1. Use the daily AECO basis delta for small moves only; for a $1 question, revalue in the XVA engine or add a second bump.

## How to run AECO −$1 and the downgrade through the XVA engine

Run the full Counterparty A netting set as what-if requests (pre-deal, base, AECO −$1 twice, downgrade, combined) and read the same outputs from each. The steps assume the XVA engine takes a market-data scenario on a pre-deal request; step 9 is the fallback if it doesn't.

1. **Book the what-if portfolio.** All Counterparty A trades after the restructure: five swap strips and five call strips, monthly, on the index the confirmations name (AECO 7A monthly or 5A daily matters for the calls). Price the existing book too, so every output is incremental. Add Company B's trades as their own netting set for the combined-name view.
2. **Translate the shock into the curve the XVA engine uses.** The desk's XVA sensitivity files carry AECO basis and NG deltas, so AECO is probably Henry Hub plus an AECO basis. If the basis is quoted in USD per MMBtu, minus 1.00 CAD/GJ becomes minus 1.0551 CAD/MMBtu divided by USD/CAD, about minus 0.75 USD/MMBtu at 1.40, on every month with NG untouched. Confirm units first; commodity delta units are still to be confirmed in the desk dictionary.
3. **Run it twice.** Run A keeps the vol surface in % (the engine default). Run B scales each month's vol by F / (F − 1) so dollar volatility is unchanged. Our model gives XVA of C$12.3mm and C$13.7mm; the true answer lies between.
4. **Check the floor.** Every shifted month must stay above zero for a lognormal engine. With a mild seasonal shape our lowest month (summer 2027) lands at \~$0.76; the desk's monthly curve may be lower. Look for floored or failed paths in the run log.
5. **Capture the same outputs every time:** MTM; EPE, ENE and 95% PFE by date with peak and timing; CVA, FVA, DVA; spot RWA and the lifetime trace (default, CVA, Op-FVA). Compute lifetime ÷ spot RWA (expect \~3 years) and peak PFE against US$275mm at the day's USD/CAD.
6. **Add three shocks:** −$0.50 (shows the curvature), +$1 (the 2027–29 net long calls), and AECO flat at $1.00 (the email's stress).
7. **Downgrade:** change the counterparty rating on the request so that the CVA proxy curve, the PD in default RWA and the CVA capital bucket (investment grade to high yield) all move. Check each one moved; a rating change that only reaches the credit curve misses the capital cliff. Then apply the downgrade to the AECO −$1 run.
8. **Limit view:** if Counterparty A's line is measured in the CCR engine rather than the XVA engine, run the same shifted curve there, or apply the approximations in the next section to its base PFE.
9. **If the XVA engine can't shift the curve:** book what-if copies with every swap price and call strike raised by $1, curve unchanged. For swaps this equals the curve shift exactly; for calls it is close. In our model it lands within 3% of run B on XVA and \~5% high on 95% PFE. Label the copies clearly and keep them out of the booking system.

## If the XVA engine can't run it: best approximations

Use the expected-MTM shortcut, anchored to the engine's base result. After a $1 drop the book is so far in the money that XVA depends almost only on expected MTM, which the trade terms give exactly. Accuracy below is measured against full revaluation in our model.

| Method | Inputs | XVA error at AECO −$1 | PFE | When |
| --- | --- | --- | --- | --- |
| Engine rerun on the shifted curve | scenario market data | reference | reference | first choice |
| What-if trades, prices and strikes +$1 | standard pre-deal request | −3% vs run B, +7% vs run A | 5–21% high | curve can't be shifted |
| Expected-MTM shortcut, anchored | trade terms, curve, vols, engine base XVA | −0.1% | no | spreadsheet, fastest |
| Normal approximation from engine base profiles | base mean MTM and EPE by date | −0.1% | 5–13% low | when PFE is needed too |
| Delta plus gamma from two bumps | CVA at AECO ±$0.10 | +1.4% | no | quick check |
| Delta only | AECO basis delta × −$1 | −17% | no | avoid for a $1 move |

**Expected-MTM shortcut, step by step**

1. For each month still to settle at date t: swap volume × (swap price − forward) + call volume × Black call value (forward, strike, vol, time to fixing), discounted from payment to t. Do it on the base curve and on the curve shifted down $1.
2. Sum by date for E\[MTM(t)\] and floor at zero to get EPE(t).
3. Compute CVA and FVA from EPE(t) with the proxy curve and funding spread (formulas below).
4. Anchor: shocked XVA ≈ engine base XVA × shortcut(shocked) / shortcut(base). On the base curve the shortcut is within 3% of the full model (C$4.92mm vs C$5.05mm), so the ratio is clean.

```latex
\mathrm{CVA} \approx \mathrm{LGD}\sum_i DF(t_i)\,\mathrm{EPE}(t_i)\,[S(t_{i-1})-S(t_i)],\qquad \mathrm{FVA}\approx s_f\sum_i DF(t_i)\,\mathrm{EPE}(t_i)\,\Delta t_i,\qquad \mathrm{EPE}(t)\approx\max(\mathrm{E}[\mathrm{MTM}(t)],0)
```

For the normal approximation, solve each date's σ from the engine's base mean μ and EPE (EPE = μΦ(μ/σ) + σφ(μ/σ)), add the step-1 shift to μ, recompute EPE, and read 95% PFE as μ + 1.645σ.

**Downgrade without a rerun**

- **CVA:** scale by the ratio of the BB+ to the BBB− proxy curve (linear to \~3%), or the counterparty CR01 measure × the % spread change. Take the BB+ curve from a BB+ energy name in the desk's counterparty curve file.
- **Default RWA:** × RW(PD at BB+) / RW(PD at BBB−) at the same LGD and maturity: \~1.2× at 0.30% to 0.45%.
- **CVA RWA:** × 7/3 for the investment-grade to high-yield risk weight.

**ROE for any scenario**

```latex
\mathrm{ROE}_s \approx \mathrm{ROE}_0 \times \frac{\mathrm{RWA}^{\mathrm{life}}_0}{\mathrm{RWA}^{\mathrm{life}}_s} \times \frac{R - \Delta\mathrm{XVA}^{\mathrm{unhedged}}_s}{R}, \qquad R = 10.95
```

## Who to bring in, and what to ask for

Credit is the bottleneck the approver expects, so bring the owners of the line, the security and the marks to tomorrow's call, and get six items from the desk before it.

- **Credit Risk (Counterparty A adjudicator):** internal rating rationale, US$275mm approval, house limit at BBB− and BB+.
- **Corporate Banking / lender group:** credit agreement terms on secured hedges, permitted hedging, the Dec 2030 maturity and the Bank's lender status.
- **Legal:** ISDA schedule and credit agreement hedge provisions; any rating trigger, cap or break we add.
- **Compliance:** Counterparty A's restricted-list status before any equity hedge.
- **Product Control:** IPV of 2029–31 AECO vols and forwards, Level 3 status, day-one P&L.
- **Market Risk:** AECO concentration and liquidity of 215k GJ/d in 2031.
- **Regulatory Capital:** SA-CCR booking (strips or months), F-IRB LGD, BA-CVA or SA-CVA for this name.

**Ask for before the call**

- [ ] Term sheet: monthly volumes, index, option style (monthly or daily), settlement dates, the C$60mm payment and its use.
- [ ] Desk marks: monthly AECO curve and vol surface for 2027–31, with IPV status.
- [ ] XVA engine pre-deal output: CVA/FVA/DVA split, LGD, proxy curve, EPE and PFE by date, lifetime RWA trace.
- [ ] Credit: internal rating rationale, current agency ratings, house limit at BBB− and BB+, master-scale PDs.
- [ ] Counterparty A: 2027–31 gas-purchase forecast, hedge book with other dealers before and after, accounting for the deferral.
- [ ] Company B: existing trades and line with the Bank, and the plan to novate or merge netting sets.

## Assumptions, model and sources

All exposure, XVA and capital figures come from an offline approximation, not the Bank's XVA or CCR engines; use them for sizing and ratios.

- **Price model:** two-factor lognormal AECO forwards (short-term factor with mean reversion 1.5, plus a long-term factor). Vols are scaled so the calls price at the desk mark implied by C$16mm gross revenue: \~31% at 1 year, \~23% at 4 years.
- **Trades:** the email's volume table; monthly settlement, fixing at the start of each month, paid \~25th of the next; calendar strips with a mild seasonal shape; flat 3% CAD discounting; 40,000 paths; PFE is the 95% quantile, the Bank's convention.
- **XVA:** CVA at a flat 110bp proxy spread and 60% LGD plus FVA at 50bp, which reproduces the C$5.05mm incremental XVA.
- **Capital:** SA-CCR (supervisory factor 18%, option vol 70%, alpha 1.4, one trade per strip); F-IRB at PD 0.30% (BBB−) or 0.45% (BB+) and LGD 40%; standalone reduced BA-CVA (risk weight 3% or 7%, DS 0.65). Lifetime RWA is the discounted time-integral of expected RWA.
- **Left out:** wrong-way risk, settlement-lag spikes, USD/CAD on the line, and Counterparty A's other dealers.
- **Gas use:** 1.2–1.5 GJ per barrel at a steam-oil ratio of \~3 is an engineering rule of thumb, not company data.

**Sources**

- [OSFI CAR 2027, chapter 8 (CVA risk)](https://www.osfi-bsif.gc.ca/sites/default/files/documents/2027-car-nfp-ch8-en.pdf) — BA-CVA and SA-CVA risk weights, effective Nov 2026 / Jan 2027
- [AER: AECO-C price](https://www.aer.ca/node/2770) — 2025 average C$1.74/GJ
- Company filings, rating-agency coverage, acquisition news and the Bank's rating-scale disclosure used for the original review are left out of this masked copy.
- Internal: the approval email chain; internal engine reconciliation notes and the desk data dictionary.
