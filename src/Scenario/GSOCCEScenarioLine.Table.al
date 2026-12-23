namespace GMSOFT.CopilotCreditEstimator;

/// <summary>
/// One agent in a scenario: monthly volume, complexity mix and the calculated Copilot Credits.
/// </summary>
table 50103 "GSO CCE Scenario Line"
{
    Caption = 'Copilot Credit Scenario Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Scenario Code"; Code[20])
        {
            Caption = 'Scenario Code';
            TableRelation = "GSO CCE Scenario";
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
        }
        field(3; "Agent Code"; Code[20])
        {
            Caption = 'Agent Code';
            TableRelation = "GSO CCE Agent";

            trigger OnValidate()
            var
                Agent: Record "GSO CCE Agent";
            begin
                if Rec."Agent Code" = '' then begin
                    Rec.Description := '';
                    Rec.Planned := false;
                end else begin
                    Agent.Get(Rec."Agent Code");
                    Rec.Description := Agent.Description;
                    Rec.Planned := Agent.Planned;
                    if (Rec."Light %" = 0) and (Rec."Medium %" = 0) and (Rec."Heavy %" = 0) then begin
                        Rec."Light %" := 60;
                        Rec."Medium %" := 30;
                        Rec."Heavy %" := 10;
                    end;
                end;
                Recalculate();
            end;
        }
        field(4; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(5; Planned; Boolean)
        {
            Caption = 'Planned';
            Editable = false;
        }
        field(10; "Monthly Volume"; Decimal)
        {
            Caption = 'Monthly Volume';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;

            trigger OnValidate()
            begin
                Recalculate();
            end;
        }
        field(11; "Light %"; Decimal)
        {
            Caption = 'Light %';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
            MaxValue = 100;

            trigger OnValidate()
            begin
                Recalculate();
            end;
        }
        field(12; "Medium %"; Decimal)
        {
            Caption = 'Medium %';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
            MaxValue = 100;

            trigger OnValidate()
            begin
                Recalculate();
            end;
        }
        field(13; "Heavy %"; Decimal)
        {
            Caption = 'Heavy %';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
            MaxValue = 100;

            trigger OnValidate()
            begin
                Recalculate();
            end;
        }
        field(14; "Avg. Lines per Document"; Decimal)
        {
            Caption = 'Avg. Lines per Document';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;

            trigger OnValidate()
            begin
                Recalculate();
            end;
        }
        field(20; "Credits Low"; Decimal)
        {
            Caption = 'Credits per Month (Low)';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(21; "Credits High"; Decimal)
        {
            Caption = 'Credits per Month (High)';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(22; "Credits Expected"; Decimal)
        {
            Caption = 'Credits per Month (Expected)';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(23; "Legacy Credits"; Decimal)
        {
            Caption = 'Credits per Month (before January 2027)';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(30; "Actual Credits"; Decimal)
        {
            Caption = 'Actual Credits per Month';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
    }

    keys
    {
        key(PK; "Scenario Code", "Line No.")
        {
            Clustered = true;
        }
        key(Agent; "Agent Code")
        {
        }
    }

    /// <summary>
    /// Recalculates the Copilot Credits of the line from the agent rates, the volume and the complexity mix.
    /// </summary>
    procedure Recalculate()
    var
        Calculator: Codeunit "GSO CCE Calculator";
    begin
        Calculator.CalculateLine(Rec);
    end;

    /// <summary>
    /// Returns the sum of the light, medium and heavy percentages. It must be 100 for agents with a complexity range.
    /// </summary>
    /// <returns>The total of the three percentages.</returns>
    procedure GetMixTotal(): Decimal
    begin
        exit(Rec."Light %" + Rec."Medium %" + Rec."Heavy %");
    end;
}
