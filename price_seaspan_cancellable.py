"""Independent price of trade 56762903 (BMO vs Seaspan): cancellable receiver swap.

BMO receives 3.21630% fixed (QTR, ACT/360) and pays 3M Term SOFR flat (QTR, ACT/360,
fixed 2 BD before period start), USD 100mm, 31-Dec-2026 to 31-Dec-2031, NYC/ModFollowing.
BMO BUYS a Bermudan right to cancel, first exercise 01-Apr-2027.
Right to cancel = long Bermudan payer swaption on the remaining swap.

Model: Hull-White 1F, trinomial tree, sigma calibrated to co-terminal ATM swaptions.
Market data (15-Dec-2026, public sources): SOFR OIS par curve, 3M Term SOFR 4.2945%.
Swaption normal vols are an ASSUMPTION (no public source) - see vol sensitivity.
"""
import QuantLib as ql

today = ql.Date(15, 12, 2026)
ql.Settings.instance().evaluationDate = today
cal = ql.UnitedStates(ql.UnitedStates.GovernmentBond)
NOTIONAL, K = 100e6, 0.0321630

# ---- SOFR OIS curve (annual-pay par rates, 15-Dec-2026) --------------------------
sofr_on = 0.0414
ois = {1: 0.0450, 2: 0.0454, 3: 0.0446, 4: 0.0441, 5: 0.0437, 7: 0.0436, 10: 0.0441}


def build_curve(shift=0.0):
    sofr = ql.Sofr()
    helpers = [ql.DepositRateHelper(ql.QuoteHandle(ql.SimpleQuote(sofr_on + shift)),
                                    ql.Period(1, ql.Days), 0, cal, ql.Following, False,
                                    ql.Actual360())]
    for y, r in ois.items():
        helpers.append(ql.OISRateHelper(2, ql.Period(y, ql.Years),
                                        ql.QuoteHandle(ql.SimpleQuote(r + shift)), sofr))
    c = ql.PiecewiseLogCubicDiscount(today, helpers, ql.Actual365Fixed())
    c.enableExtrapolation()
    return ql.YieldTermStructureHandle(c)


def term_sofr_index(curve):
    return ql.IborIndex("TermSOFR3M", ql.Period(3, ql.Months), 2, ql.USDCurrency(), cal,
                        ql.ModifiedFollowing, False, ql.Actual360(), curve)


def make_swap(swap_type, start, curve, rate=K):
    idx = term_sofr_index(curve)
    sch = ql.Schedule(start, ql.Date(31, 12, 2031), ql.Period(3, ql.Months), cal,
                      ql.ModifiedFollowing, ql.ModifiedFollowing,
                      ql.DateGeneration.Backward, False)
    sw = ql.VanillaSwap(swap_type, NOTIONAL, sch, rate, ql.Actual360(), sch, idx, 0.0,
                        ql.Actual360())
    sw.setPricingEngine(ql.DiscountingSwapEngine(curve))
    return sw, sch, idx


CALLS = [cal.adjust(ql.Date(1, m, y)) for y in range(2027, 2032) for m in (1, 4, 7, 10)
         if ql.Date(1, 4, 2027) <= ql.Date(1, m, y) <= ql.Date(1, 10, 2031)]  # booked: 1-Apr-27..1-Oct-31


def price(normal_vol=0.0100, a=0.03, shift=0.0, first_only=False, rate=K, cancel_from="period_start"):
    """cancel_from='period_start': a call on the 1st cancels the period that began on the prior
    coupon date (modelled as exercise on that coupon date; ~1 day of accrual ignored).
    cancel_from='next_coupon': a call on the 1st cancels only from the next coupon date."""
    curve = build_curve(shift)
    rec, sch, idx = make_swap(ql.VanillaSwap.Receiver, ql.Date(31, 12, 2026), curve, rate)
    # exercise dates: coupon dates 31-Mar-2027 .. 30-Sep-2031 (proxy for 01-Apr-2027 notice)
    if cancel_from == "period_start":
        ex_dates = [d for d in sch.dates() if ql.Date(30, 3, 2027) < d < ql.Date(31, 12, 2031)]
    else:
        ex_dates = list(CALLS)
    if first_only:
        ex_dates = ex_dates[:1]
    # underlying of the cancel right: payer swap on remaining periods from first exercise
    payer, _, _ = make_swap(ql.VanillaSwap.Payer, ql.Date(31, 3, 2027), curve, rate)

    # calibrate HW sigma to co-terminal ATM swaptions (normal vols)
    model = ql.HullWhite(curve, a, 0.01)
    helpers = []
    for d in ex_dates:
        months = int(round((ql.Date(31, 12, 2031) - d) / 30.4375))
        if months < 2:
            continue
        h = ql.SwaptionHelper(d, ql.Period(months, ql.Months),
                              ql.QuoteHandle(ql.SimpleQuote(normal_vol)), idx,
                              ql.Period(3, ql.Months), ql.Actual360(), ql.Actual360(), curve,
                              ql.BlackCalibrationHelper.RelativePriceError, ql.nullDouble(),
                              1.0, ql.Normal)
        h.setPricingEngine(ql.JamshidianSwaptionEngine(model))
        helpers.append(h)
    model.calibrate(helpers, ql.LevenbergMarquardt(), ql.EndCriteria(400, 100, 1e-8, 1e-8, 1e-8),
                    ql.NoConstraint(), [], [True, False])  # fix mean reversion, fit sigma
    sigma = model.params()[1]

    opt = ql.Swaption(payer, ql.BermudanExercise(ex_dates))
    opt.setPricingEngine(ql.TreeSwaptionEngine(model, 400))
    # first-period exposure: value if cancelled at first date for sure
    first_cf = sum(c.amount() * curve.discount(c.date()) for c in rec.leg(0)[:1]) - \
        sum(c.amount() * curve.discount(c.date()) for c in rec.leg(1)[:1])
    return dict(swap=rec.NPV(), option=opt.NPV(), total=rec.NPV() + opt.NPV(),
                par=rec.fairRate(), sigma=sigma, first_period=first_cf,
                fwd_fix=idx.fixing(ql.Date(29, 12, 2026)))


if __name__ == "__main__":
    base = price()
    print("Base (100bp normal vol, a=3%):")
    for k, v in base.items():
        print(f"  {k:13s} {v:,.6f}" if k in ("par", "sigma", "fwd_fix") else f"  {k:13s} {v:,.0f}")
    eu = price(first_only=True)
    nb = price(cancel_from="next_coupon")
    print(f"\nIf a 1st-of-month call cancels only from the NEXT coupon date: option {nb['option']:,.0f}  total {nb['total']:,.0f}")
    print(f"\nOne-time call (01-Apr-2027 only): option {eu['option']:,.0f}  total {eu['total']:,.0f}")
    print("\nVol sensitivity (total package PV):")
    for v in (0.0080, 0.0100, 0.0120):
        r = price(normal_vol=v)
        print(f"  {v*1e4:.0f}bp: option {r['option']:,.0f}  total {r['total']:,.0f}")
    print("\nParallel curve shift (total package PV):")
    for s in (-0.0100, -0.0050, 0.0, 0.0050):
        r = price(shift=s)
        print(f"  {s*1e4:+.0f}bp: swap {r['swap']:,.0f}  option {r['option']:,.0f}  total {r['total']:,.0f}")
    print("\nMean reversion sensitivity:")
    for a in (0.001, 0.03, 0.06):
        r = price(a=a)
        print(f"  a={a:.2f}: total {r['total']:,.0f}")
    # flat normal vol that reproduces the system NPV (38,997.55)
    lo, hi = 0.0080, 0.0120
    for _ in range(30):
        mid = (lo + hi) / 2
        if price(normal_vol=mid)["total"] < 38997.55:
            lo = mid
        else:
            hi = mid
    print(f"\nFlat normal vol that reproduces system NPV 38,997.55: {mid*1e4:.1f}bp")
    up, dn = price(shift=0.0001), price(shift=-0.0001)
    print(f"Package PV01 (+1bp parallel): {(up['total']-dn['total'])/2:,.0f}")
    v1 = price(normal_vol=0.0101)
    print(f"Package vega (+1bp normal vol): {v1['total']-base['total']:,.0f}")
