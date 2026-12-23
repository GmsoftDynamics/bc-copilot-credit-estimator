namespace GMSOFT.CopilotCreditEstimator;

/// <summary>
/// Loads the prices and the agent rates that Microsoft published for the complexity-based billing from January 2027.
/// Source: https://www.microsoft.com/en-us/licensing/news/d365agents-copilot-credits (dated 3 December 2026).
/// </summary>
codeunit 50101 "GSO CCE Default Data"
{
    /// <summary>
    /// Inserts the default setup, agents and a demo scenario.
    /// </summary>
    /// <param name="Overwrite">True to reset the setup and the Microsoft agents to the defaults. Agents that the user added are never touched.</param>
    procedure LoadDefaults(Overwrite: Boolean)
    begin
        LoadSetup(Overwrite);

        InsertRangeAgent(
            PayablesCodeTok, PayablesDescLbl, InvoiceUnitLbl, 70, 75, 75, 150, 150, 300, 50, 5, Overwrite);
        InsertRangeAgent(
            SalesOrderCodeTok, SalesOrderDescLbl, RequestUnitLbl, 30, 50, 50, 120, 120, 250, 16.5, 0, Overwrite);
        InsertRangeAgent(
            ExpenseCodeTok, ExpenseDescLbl, ExpenseUnitLbl, 10, 15, 15, 20, 25, 30, 25, 0, Overwrite);
        InsertFixedAgent(McpCodeTok, McpDescLbl, McpUnitLbl, 0.1, Overwrite);
        InsertSampleCustomAgent();
        InsertDemoScenario();
    end;

    local procedure LoadSetup(Overwrite: Boolean)
    var
        Setup: Record "GSO CCE Setup";
    begin
        Setup.GetOrCreate();
        if not Overwrite then
            exit;

        Setup.SetDefaults();
        Setup.Modify();
    end;

    local procedure InsertRangeAgent(AgentCode: Code[20]; AgentDescription: Text[100]; BillingUnit: Text[50]; LightLow: Decimal; LightHigh: Decimal; MediumLow: Decimal; MediumHigh: Decimal; HeavyLow: Decimal; HeavyHigh: Decimal; LegacyBase: Decimal; LegacyPerLine: Decimal; Overwrite: Boolean)
    var
        Agent: Record "GSO CCE Agent";
        Exists: Boolean;
    begin
        Exists := Agent.Get(AgentCode);
        if Exists and not Overwrite then
            exit;

        if not Exists then begin
            Agent.Init();
            Agent."Code" := AgentCode;
        end;
        Agent.Description := AgentDescription;
        Agent."Billing Unit" := BillingUnit;
        Agent."Rate Model" := Agent."Rate Model"::"Complexity Range";
        Agent.Planned := false;
        Agent."Microsoft Published" := true;
        Agent."Source URL" := SourceUrlTok;
        Agent."Light Low Credits" := LightLow;
        Agent."Light High Credits" := LightHigh;
        Agent."Medium Low Credits" := MediumLow;
        Agent."Medium High Credits" := MediumHigh;
        Agent."Heavy Low Credits" := HeavyLow;
        Agent."Heavy High Credits" := HeavyHigh;
        Agent."Legacy Base Credits" := LegacyBase;
        Agent."Legacy Credits per Line" := LegacyPerLine;
        if Exists then
            Agent.Modify()
        else
            Agent.Insert();
    end;

    local procedure InsertFixedAgent(AgentCode: Code[20]; AgentDescription: Text[100]; BillingUnit: Text[50]; FixedCredits: Decimal; Overwrite: Boolean)
    var
        Agent: Record "GSO CCE Agent";
        Exists: Boolean;
    begin
        Exists := Agent.Get(AgentCode);
        if Exists and not Overwrite then
            exit;

        if not Exists then begin
            Agent.Init();
            Agent."Code" := AgentCode;
        end;
        Agent.Description := AgentDescription;
        Agent."Billing Unit" := BillingUnit;
        Agent."Rate Model" := Agent."Rate Model"::"Fixed per Unit";
        Agent.Planned := false;
        Agent."Microsoft Published" := true;
        Agent."Source URL" := SourceUrlTok;
        Agent."Fixed Credits per Unit" := FixedCredits;
        if Exists then
            Agent.Modify()
        else
            Agent.Insert();
    end;

    local procedure InsertSampleCustomAgent()
    var
        Agent: Record "GSO CCE Agent";
    begin
        if Agent.Get(SampleCodeTok) then
            exit;

        Agent.Init();
        Agent."Code" := SampleCodeTok;
        Agent.Description := SampleDescLbl;
        Agent."Billing Unit" := TaskUnitLbl;
        Agent."Rate Model" := Agent."Rate Model"::"Custom Steps";
        Agent.Planned := true;
        Agent."Microsoft Published" := false;
        Agent."Gen. Answers per Task" := 2;
        Agent."Agent Actions per Task" := 4;
        Agent."MCP Calls per Task" := 10;
        Agent."Uncertainty %" := 100;
        Agent.Insert();
    end;

    local procedure InsertDemoScenario()
    var
        Scenario: Record "GSO CCE Scenario";
    begin
        if Scenario.Get(DemoCodeTok) then
            exit;

        Scenario.Init();
        Scenario."Code" := DemoCodeTok;
        Scenario.Description := DemoDescLbl;
        Scenario.Insert();

        InsertDemoLine(10000, PayablesCodeTok, 400, 60, 30, 10, 4.1);
        InsertDemoLine(20000, SalesOrderCodeTok, 300, 50, 30, 20, 0);
        InsertDemoLine(30000, ExpenseCodeTok, 250, 70, 20, 10, 0);
        InsertDemoLine(40000, McpCodeTok, 20000, 0, 0, 0, 0);
        InsertDemoLine(50000, SampleCodeTok, 500, 0, 0, 0, 0);
    end;

    local procedure InsertDemoLine(LineNo: Integer; AgentCode: Code[20]; Volume: Decimal; LightPct: Decimal; MediumPct: Decimal; HeavyPct: Decimal; AvgLines: Decimal)
    var
        Agent: Record "GSO CCE Agent";
        ScenarioLine: Record "GSO CCE Scenario Line";
    begin
        if not Agent.Get(AgentCode) then
            exit;

        ScenarioLine.Init();
        ScenarioLine."Scenario Code" := DemoCodeTok;
        ScenarioLine."Line No." := LineNo;
        ScenarioLine."Agent Code" := AgentCode;
        ScenarioLine.Description := Agent.Description;
        ScenarioLine."Monthly Volume" := Volume;
        ScenarioLine."Light %" := LightPct;
        ScenarioLine."Medium %" := MediumPct;
        ScenarioLine."Heavy %" := HeavyPct;
        ScenarioLine."Avg. Lines per Document" := AvgLines;
        ScenarioLine.Recalculate();
        ScenarioLine.Insert();
    end;

    var
        PayablesCodeTok: Label 'PAYABLES', Locked = true;
        SalesOrderCodeTok: Label 'SALESORDER', Locked = true;
        ExpenseCodeTok: Label 'EXPENSE', Locked = true;
        McpCodeTok: Label 'MCP', Locked = true;
        SampleCodeTok: Label 'CUSTOM-SAMPLE', Locked = true;
        DemoCodeTok: Label 'DEMO', Locked = true;
        SourceUrlTok: Label 'https://www.microsoft.com/en-us/licensing/news/d365agents-copilot-credits', Locked = true;
        PayablesDescLbl: Label 'Payables Agent';
        SalesOrderDescLbl: Label 'Sales Order Agent';
        ExpenseDescLbl: Label 'Expense Agent';
        McpDescLbl: Label 'Business Central MCP tools';
        SampleDescLbl: Label 'Sample planned custom agent';
        DemoDescLbl: Label 'Demo company, one month';
        InvoiceUnitLbl: Label 'Vendor invoice';
        RequestUnitLbl: Label 'Customer request (assumed unit)';
        ExpenseUnitLbl: Label 'Expense (assumed unit)';
        McpUnitLbl: Label 'MCP tool call';
        TaskUnitLbl: Label 'Task';
}
