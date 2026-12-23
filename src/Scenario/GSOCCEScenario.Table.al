namespace GMSOFT.CopilotCreditEstimator;

/// <summary>
/// A what-if estimate for one company or one month: a set of agents with their monthly volumes.
/// </summary>
table 50102 "GSO CCE Scenario"
{
    Caption = 'Copilot Credit Scenario';
    DataClassification = CustomerContent;
    LookupPageId = "GSO CCE Scenarios";
    DrillDownPageId = "GSO CCE Scenarios";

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
        field(10; "Credits Low"; Decimal)
        {
            Caption = 'Credits per Month (Low)';
            FieldClass = FlowField;
            CalcFormula = sum("GSO CCE Scenario Line"."Credits Low" where("Scenario Code" = field("Code")));
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(11; "Credits High"; Decimal)
        {
            Caption = 'Credits per Month (High)';
            FieldClass = FlowField;
            CalcFormula = sum("GSO CCE Scenario Line"."Credits High" where("Scenario Code" = field("Code")));
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(12; "Credits Expected"; Decimal)
        {
            Caption = 'Credits per Month (Expected)';
            FieldClass = FlowField;
            CalcFormula = sum("GSO CCE Scenario Line"."Credits Expected" where("Scenario Code" = field("Code")));
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(13; "Legacy Credits"; Decimal)
        {
            Caption = 'Credits per Month (before January 2027)';
            FieldClass = FlowField;
            CalcFormula = sum("GSO CCE Scenario Line"."Legacy Credits" where("Scenario Code" = field("Code")));
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(14; "Actual Credits"; Decimal)
        {
            Caption = 'Actual Credits per Month';
            FieldClass = FlowField;
            CalcFormula = sum("GSO CCE Scenario Line"."Actual Credits" where("Scenario Code" = field("Code")));
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(15; "Planned Credits Expected"; Decimal)
        {
            Caption = 'Planned Agents Credits (Expected)';
            FieldClass = FlowField;
            CalcFormula = sum("GSO CCE Scenario Line"."Credits Expected" where("Scenario Code" = field("Code"), Planned = const(true)));
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            Editable = false;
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
        fieldgroup(DropDown; "Code", Description)
        {
        }
    }

    trigger OnDelete()
    var
        ScenarioLine: Record "GSO CCE Scenario Line";
    begin
        ScenarioLine.SetRange("Scenario Code", Rec."Code");
        if not ScenarioLine.IsEmpty() then
            ScenarioLine.DeleteAll(true);
    end;
}
