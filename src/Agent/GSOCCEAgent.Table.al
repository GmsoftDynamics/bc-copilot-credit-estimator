namespace GMSOFT.CopilotCreditEstimator;

/// <summary>
/// An agent or AI tool with its Copilot Credit rates. Microsoft agents use published complexity ranges,
/// MCP uses a fixed rate, and planned custom agents are described by the steps of one task.
/// </summary>
table 50101 "GSO CCE Agent"
{
    Caption = 'Copilot Credit Agent';
    DataClassification = CustomerContent;
    LookupPageId = "GSO CCE Agents";
    DrillDownPageId = "GSO CCE Agents";

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            NotBlank = true;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(3; "Billing Unit"; Text[50])
        {
            Caption = 'Billing Unit';
        }
        field(4; "Rate Model"; Enum "GSO CCE Rate Model")
        {
            Caption = 'Rate Model';
        }
        field(5; Planned; Boolean)
        {
            Caption = 'Planned';
        }
        field(6; "Microsoft Published"; Boolean)
        {
            Caption = 'Microsoft Published';
        }
        field(7; "Source URL"; Text[250])
        {
            Caption = 'Source URL';
            ExtendedDatatype = URL;
        }
        field(10; "Light Low Credits"; Decimal)
        {
            Caption = 'Light Low Credits';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(11; "Light High Credits"; Decimal)
        {
            Caption = 'Light High Credits';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(12; "Medium Low Credits"; Decimal)
        {
            Caption = 'Medium Low Credits';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(13; "Medium High Credits"; Decimal)
        {
            Caption = 'Medium High Credits';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(14; "Heavy Low Credits"; Decimal)
        {
            Caption = 'Heavy Low Credits';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(15; "Heavy High Credits"; Decimal)
        {
            Caption = 'Heavy High Credits';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(20; "Fixed Credits per Unit"; Decimal)
        {
            Caption = 'Fixed Credits per Unit';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(30; "Gen. Answers per Task"; Decimal)
        {
            Caption = 'Generative Answers per Task';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(31; "Agent Actions per Task"; Decimal)
        {
            Caption = 'Agent Actions per Task';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(32; "MCP Calls per Task"; Decimal)
        {
            Caption = 'MCP Tool Calls per Task';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(33; "AI Basic Resp. per Task"; Decimal)
        {
            Caption = 'AI Tool Basic Responses per Task';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(34; "AI Std. Resp. per Task"; Decimal)
        {
            Caption = 'AI Tool Standard Responses per Task';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(35; "AI Prem. Resp. per Task"; Decimal)
        {
            Caption = 'AI Tool Premium Responses per Task';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(36; "Uncertainty %"; Decimal)
        {
            Caption = 'Uncertainty %';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(40; "Legacy Base Credits"; Decimal)
        {
            Caption = 'Legacy Base Credits';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(41; "Legacy Credits per Line"; Decimal)
        {
            Caption = 'Legacy Credits per Line';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Code", Description, "Billing Unit")
        {
        }
        fieldgroup(Brick; "Code", Description, "Rate Model")
        {
        }
    }

    trigger OnDelete()
    var
        ScenarioLine: Record "GSO CCE Scenario Line";
    begin
        ScenarioLine.SetRange("Agent Code", Rec."Code");
        if not ScenarioLine.IsEmpty() then
            Error(AgentInUseErr, Rec."Code");
    end;

    var
        AgentInUseErr: Label 'Agent %1 is used on one or more scenario lines. Remove those lines before you delete the agent.', Comment = '%1 = agent code';
}
