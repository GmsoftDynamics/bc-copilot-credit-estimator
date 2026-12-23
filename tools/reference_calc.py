#!/usr/bin/env python3
"""Reference implementation of the estimator maths (mirrors codeunit "GSO CCE Calculator").

Run it to check the AL results or to estimate without Business Central:
    python3 tools/reference_calc.py
Rates: Microsoft licensing notice of 3 December 2026, checked 23 December 2026.
"""
import math

PAYG = 0.01          # USD per Copilot Credit, pay-as-you-go
PACK_SIZE = 25_000   # credits per capacity pack per month
PACK_PRICE = 250.0   # USD list price from 1 January 2027
STEP = {"gen_answer": 2, "agent_action": 5, "mcp_call": 0.1,
        "ai_basic": 0.1, "ai_standard": 1.5, "ai_premium": 10}

# (light_low, light_high, medium_low, medium_high, heavy_low, heavy_high, legacy_base, legacy_per_line)
RANGE_AGENTS = {
    "PAYABLES":   (70, 75, 75, 150, 150, 300, 50, 5),
    "SALESORDER": (30, 50, 50, 120, 120, 250, 16.5, 0),
    "EXPENSE":    (10, 15, 15, 20, 25, 30, 25, 0),
}


def range_agent(code, volume, light, medium, heavy, avg_lines=0):
    assert light + medium + heavy == 100, "mix must total 100%"
    ll, lh, ml, mh, hl, hh, base, per_line = RANGE_AGENTS[code]
    low = volume * (light * ll + medium * ml + heavy * hl) / 100
    high = volume * (light * lh + medium * mh + heavy * hh) / 100
    legacy = volume * (base + per_line * avg_lines)
    return low, high, legacy


def fixed(volume, credits_per_unit):
    c = volume * credits_per_unit
    return c, c, 0.0


def custom(volume, uncertainty_pct=0, **steps):
    base = sum(STEP[k] * n for k, n in steps.items())
    return volume * base, volume * base * (1 + uncertainty_pct / 100), 0.0


def cheapest_mix(credits):
    best = (round(credits * PAYG, 2), 0)
    for packs in range(1, math.ceil(credits / PACK_SIZE) + 1):
        cost = packs * PACK_PRICE + round(max(0, credits - packs * PACK_SIZE) * PAYG, 2)
        if cost < best[0]:
            best = (cost, packs)
    return best


if __name__ == "__main__":
    lines = {
        "Payables Agent, 400 invoices (60/30/10)": range_agent("PAYABLES", 400, 60, 30, 10, avg_lines=4.1),
        "Sales Order Agent, 300 requests (50/30/20)": range_agent("SALESORDER", 300, 50, 30, 20),
        "Expense Agent, 250 expenses (70/20/10)": range_agent("EXPENSE", 250, 70, 20, 10),
        "MCP tools, 20,000 calls": fixed(20000, 0.1),
        "Planned custom agent, 500 tasks": custom(500, 100, gen_answer=2, agent_action=4, mcp_call=10),
    }
    tot = [0, 0, 0]
    print(f"{'Line':46} {'legacy':>9} {'low':>9} {'expected':>9} {'high':>9}")
    for name, (low, high, legacy) in lines.items():
        print(f"{name:46} {legacy:9,.0f} {low:9,.0f} {(low + high) / 2:9,.0f} {high:9,.0f}")
        tot = [tot[0] + legacy, tot[1] + low, tot[2] + high]
    exp = (tot[1] + tot[2]) / 2
    print(f"{'TOTAL credits':46} {tot[0]:9,.0f} {tot[1]:9,.0f} {exp:9,.0f} {tot[2]:9,.0f}")
    print(f"{'PAYG cost (USD)':46} {tot[0]*PAYG:9,.2f} {tot[1]*PAYG:9,.2f} {exp*PAYG:9,.2f} {tot[2]*PAYG:9,.2f}")
    print("Packs only, expected:", math.ceil(exp / PACK_SIZE), "packs =", math.ceil(exp / PACK_SIZE) * PACK_PRICE)
    print("Cheapest mix, expected (cost, packs):", cheapest_mix(exp))
