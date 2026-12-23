namespace GMSOFT.CopilotCreditEstimator;

/// <summary>
/// Calculates Copilot Credits and cost. All estimates are ranges because Microsoft publishes ranges.
/// </summary>
codeunit 50100 "GSO CCE Calculator"
{
    /// <summary>
    /// Calculates the low and high Copilot Credits for one unit (one invoice, one request, one MCP call) of an agent.
    /// </summary>
    /// <param name="Agent">The agent with its rates.</param>
    /// <param name="LightPct">Share of light tasks, in percent.</param>
    /// <param name="MediumPct">Share of medium tasks, in percent.</param>
    /// <param name="HeavyPct">Share of heavy tasks, in percent.</param>
    /// <param name="CreditsLow">Returns the low estimate per unit.</param>
    /// <param name="CreditsHigh">Returns the high estimate per unit.</param>
    /// <returns>False when the complexity mix does not add up to 100 percent; the estimates are then zero.</returns>
    procedure GetCreditsPerUnit(Agent: Record "GSO CCE Agent"; LightPct: Decimal; MediumPct: Decimal; HeavyPct: Decimal; var CreditsLow: Decimal; var CreditsHigh: Decimal): Boolean
    var
        Setup: Record "GSO CCE Setup";
        BaseCredits: Decimal;
    begin
        CreditsLow := 0;
        CreditsHigh := 0;

        case Agent."Rate Model" of
            Agent."Rate Model"::"Complexity Range":
                begin
                    if LightPct + MediumPct + HeavyPct <> 100 then
                        exit(false);

                    CreditsLow := (LightPct * Agent."Light Low Credits" + MediumPct * Agent."Medium Low Credits" + HeavyPct * Agent."Heavy Low Credits") / 100;
                    CreditsHigh := (LightPct * Agent."Light High Credits" + MediumPct * Agent."Medium High Credits" + HeavyPct * Agent."Heavy High Credits") / 100;
                end;
            Agent."Rate Model"::"Fixed per Unit":
                begin
                    CreditsLow := Agent."Fixed Credits per Unit";
                    CreditsHigh := Agent."Fixed Credits per Unit";
                end;
            Agent."Rate Model"::"Custom Steps":
                begin
                    Setup.GetOrCreate();
                    BaseCredits :=
                        Agent."Gen. Answers per Task" * Setup."Generative Answer Credits" +
                        Agent."Agent Actions per Task" * Setup."Agent Action Credits" +
                        Agent."MCP Calls per Task" * Setup."MCP Tool Call Credits" +
                        Agent."AI Basic Resp. per Task" * Setup."AI Tool Basic Credits" +
                        Agent."AI Std. Resp. per Task" * Setup."AI Tool Standard Credits" +
                        Agent."AI Prem. Resp. per Task" * Setup."AI Tool Premium Credits";
                    CreditsLow := BaseCredits;
                    CreditsHigh := BaseCredits * (1 + Agent."Uncertainty %" / 100);
                end;
        end;

        exit(true);
    end;

    /// <summary>
    /// Returns the widest credit range of one unit of an agent: all light tasks for the low end, all heavy tasks for the high end.
    /// </summary>
    /// <param name="Agent">The agent with its rates.</param>
    /// <param name="CreditsLow">Returns the lowest credits per unit.</param>
    /// <param name="CreditsHigh">Returns the highest credits per unit.</param>
    procedure GetCreditRangePerUnit(Agent: Record "GSO CCE Agent"; var CreditsLow: Decimal; var CreditsHigh: Decimal)
    var
        Unused: Decimal;
    begin
        GetCreditsPerUnit(Agent, 100, 0, 0, CreditsLow, Unused);
        GetCreditsPerUnit(Agent, 0, 0, 100, Unused, CreditsHigh);
    end;

    /// <summary>
    /// Calculates the monthly Copilot Credits of a scenario line. The line is not modified in the database.
    /// </summary>
    /// <param name="ScenarioLine">The line to calculate.</param>
    procedure CalculateLine(var ScenarioLine: Record "GSO CCE Scenario Line")
    var
        Agent: Record "GSO CCE Agent";
        CreditsLow: Decimal;
        CreditsHigh: Decimal;
    begin
        ScenarioLine."Credits Low" := 0;
        ScenarioLine."Credits High" := 0;
        ScenarioLine."Credits Expected" := 0;
        ScenarioLine."Legacy Credits" := 0;

        if ScenarioLine."Agent Code" = '' then
            exit;
        if not Agent.Get(ScenarioLine."Agent Code") then
            exit;

        ScenarioLine.Planned := Agent.Planned;

        if not GetCreditsPerUnit(Agent, ScenarioLine."Light %", ScenarioLine."Medium %", ScenarioLine."Heavy %", CreditsLow, CreditsHigh) then
            exit;

        ScenarioLine."Credits Low" := ScenarioLine."Monthly Volume" * CreditsLow;
        ScenarioLine."Credits High" := ScenarioLine."Monthly Volume" * CreditsHigh;
        ScenarioLine."Credits Expected" := (ScenarioLine."Credits Low" + ScenarioLine."Credits High") / 2;
        ScenarioLine."Legacy Credits" :=
            ScenarioLine."Monthly Volume" * (Agent."Legacy Base Credits" + Agent."Legacy Credits per Line" * ScenarioLine."Avg. Lines per Document");
    end;

    /// <summary>
    /// Recalculates and saves all lines of a scenario, for example after agent rates were changed.
    /// </summary>
    /// <param name="ScenarioCode">The scenario to recalculate.</param>
    procedure RecalculateScenario(ScenarioCode: Code[20])
    var
        ScenarioLine: Record "GSO CCE Scenario Line";
    begin
        ScenarioLine.SetRange("Scenario Code", ScenarioCode);
        if ScenarioLine.FindSet(true) then
            repeat
                CalculateLine(ScenarioLine);
                ScenarioLine.Modify(true);
            until ScenarioLine.Next() = 0;
    end;

    /// <summary>
    /// Returns the pay-as-you-go cost of a number of Copilot Credits.
    /// </summary>
    /// <param name="Credits">The Copilot Credits consumed in a month.</param>
    /// <returns>The cost in the setup currency.</returns>
    procedure GetPayAsYouGoCost(Credits: Decimal): Decimal
    var
        Setup: Record "GSO CCE Setup";
    begin
        Setup.GetOrCreate();
        exit(Round(Credits * Setup."PAYG Price per Credit", 0.01));
    end;

    /// <summary>
    /// Returns how many prepaid capacity packs are needed to cover the credits without any pay-as-you-go.
    /// </summary>
    /// <param name="Credits">The Copilot Credits consumed in a month.</param>
    /// <returns>The number of packs.</returns>
    procedure GetPacksNeeded(Credits: Decimal): Integer
    var
        Setup: Record "GSO CCE Setup";
    begin
        Setup.GetOrCreate();
        if (Setup."Pack Size (Credits)" = 0) or (Credits <= 0) then
            exit(0);

        exit(Round(Credits / Setup."Pack Size (Credits)", 1, '>'));
    end;

    /// <summary>
    /// Returns the cost when everything is covered by prepaid capacity packs.
    /// </summary>
    /// <param name="Credits">The Copilot Credits consumed in a month.</param>
    /// <returns>The cost in the setup currency.</returns>
    procedure GetPacksOnlyCost(Credits: Decimal): Decimal
    var
        Setup: Record "GSO CCE Setup";
    begin
        Setup.GetOrCreate();
        exit(GetPacksNeeded(Credits) * Setup."Pack Price per Month");
    end;

    /// <summary>
    /// Finds the cheapest mix of prepaid packs and pay-as-you-go for the overage. Prepaid capacity is consumed first.
    /// </summary>
    /// <param name="Credits">The Copilot Credits consumed in a month.</param>
    /// <param name="BestPacks">Returns the number of packs in the cheapest mix.</param>
    /// <returns>The cost of the cheapest mix in the setup currency.</returns>
    procedure GetCheapestMixCost(Credits: Decimal; var BestPacks: Integer): Decimal
    var
        Setup: Record "GSO CCE Setup";
        Packs: Integer;
        MaxPacks: Integer;
        Overage: Decimal;
        Cost: Decimal;
        BestCost: Decimal;
    begin
        Setup.GetOrCreate();
        BestPacks := 0;
        BestCost := GetPayAsYouGoCost(Credits);
        MaxPacks := GetPacksNeeded(Credits);

        for Packs := 1 to MaxPacks do begin
            Overage := Credits - Packs * Setup."Pack Size (Credits)";
            if Overage < 0 then
                Overage := 0;
            Cost := Packs * Setup."Pack Price per Month" + Round(Overage * Setup."PAYG Price per Credit", 0.01);
            if Cost < BestCost then begin
                BestCost := Cost;
                BestPacks := Packs;
            end;
        end;

        exit(BestCost);
    end;
}
