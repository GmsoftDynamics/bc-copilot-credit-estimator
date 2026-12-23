# Copilot Credit Estimator for Business Central

A small, free AL extension that answers one question before you switch on an agent:
**what will it cost per month?**

From 4 January 2027 Microsoft bills the Business Central agents by task complexity instead of a
fixed number of Copilot Credits per action, and Business Central MCP tool calls cost 0.1 credit each.
The estimator turns Microsoft's published ranges into a low, expected and high monthly figure for

- the agents you already use (Payables, Sales Order, Expense),
- MCP tool calls,
- **agents you only plan to build**, described by the steps of one task.

Background and worked example: <https://www.insidebusinesscentral.com>

![Estimate first, switch on second](docs/img/estimate-flow.png)

## What you get

| Page | What it does |
|---|---|
| **Copilot Credit Scenarios** | One scenario per customer or month. Lines hold the agent, the monthly volume and the light / medium / heavy mix. Shows credits (before January 2027, low, expected, high), pay-as-you-go cost, packs needed and the cheapest mix of packs and pay-as-you-go. |
| **Copilot Credit Agents** | The rate table. Microsoft agents come with the published ranges; add your own planned agents with the *Custom Steps* rate model. |
| **Copilot Credit Estimator Setup** | Price per credit, pack size and price, and the feature rates used for custom agents. Everything is editable. |

A `DEMO` scenario and a sample planned agent are created on install.

## How the numbers are calculated

- **Complexity Range** (Microsoft agents): `volume x sum(mix % x range)` for the low and the high end. Expected is the midpoint.
- **Fixed per Unit** (MCP): `volume x 0.1`.
- **Custom Steps** (planned agents): `generative answers x 2 + agent actions x 5 + MCP calls x 0.1 + AI tool responses (basic 0.1, standard 1.5, premium 10)`; the high estimate adds your *Uncertainty %*.
- **Cost**: pay-as-you-go at USD 0.01 per credit; packs of 25,000 credits at USD 250 per month (list price from 1 January 2027).

`tools/reference_calc.py` holds the same maths in Python, so you can check the AL results or estimate without Business Central.

## Default rates (checked 23 December 2026)

| Agent | Light | Medium | Heavy | Before January 2027 |
|---|---|---|---|---|
| Payables Agent, per invoice | 70-75 | 75-150 | 150-300 | 50 + 5 per line |
| Sales Order Agent, per request* | 30-50 | 50-120 | 120-250 | about 16.5 (Microsoft's example) |
| Expense Agent, per expense* | 10-15 | 15-20 | 25-30 | 25 (+15 per approval policy) |
| Business Central MCP tools, per call | 0.1 | 0.1 | 0.1 | - |

\* Microsoft does not state the billing unit for these two agents; "per request" and "per expense" are assumptions.

Sources:
[Microsoft licensing notice, 3 Dec 2026](https://www.microsoft.com/en-us/licensing/news/d365agents-copilot-credits) ·
[Partner Center announcements, Dec 2026](https://learn.microsoft.com/en-us/partner-center/announcements/2026-december) ·
[Manage consumption-based billing](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/tenant-admin-center-manage-consumption-billing) ·
[Copilot Studio billing rates](https://learn.microsoft.com/en-us/microsoft-copilot-studio/requirements-messages-management)

## Important limits

- The ranges are **Microsoft's estimates, not a price list**. Real consumption depends on your documents.
- Microsoft has **not published billing events for custom Business Central agents** (AI development toolkit). The *Custom Steps* model uses the Copilot Studio feature rates as a stand-in. Measure in a sandbox before you promise a number to a customer.
- No currency conversion. Prices are USD list prices; change them in the setup.

## Compare with actuals

Use the **AI consumption overview** page in Business Central, the Power Platform admin center, or
telemetry event `RT0055`. `kql/actual-consumption.kql` gives credits per agent and month; type the
totals into *Actual Credits per Month* on the scenario lines.

## Install

1. Clone the repository and open it in VS Code with the AL Language extension.
2. Download symbols (Business Central 26.0 or later) and publish to a sandbox.
3. Assign the permission set **GSO CCE**, then search for **Copilot Credit Scenarios**.

Object IDs 50100-50149, prefix `GSO`. No dependencies beyond the base application, no data leaves the tenant.

## License

MIT. Use it, change it, ship it. No warranty; the estimate is not an offer from Microsoft or from GMSOFT.
