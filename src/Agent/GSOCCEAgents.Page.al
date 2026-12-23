namespace GMSOFT.CopilotCreditEstimator;

page 50101 "GSO CCE Agents"
{
    Caption = 'Copilot Credit Agents';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "GSO CCE Agent";
    CardPageId = "GSO CCE Agent Card";
    Editable = false;
    AdditionalSearchTerms = 'copilot credits,agent rates,ai billing';

    layout
    {
        area(Content)
        {
            repeater(Agents)
            {
                field("Code"; Rec."Code")
                {
                    ToolTip = 'Specifies the code of the agent or AI tool.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies what the agent or AI tool does.';
                }
                field("Billing Unit"; Rec."Billing Unit")
                {
                    ToolTip = 'Specifies what one unit of volume is, for example an invoice or an MCP call.';
                }
                field("Rate Model"; Rec."Rate Model")
                {
                    ToolTip = 'Specifies how the Copilot Credits of one task are worked out.';
                }
                field(Planned; Rec.Planned)
                {
                    ToolTip = 'Specifies that the agent is not implemented yet and the estimate is made before development.';
                }
                field("Microsoft Published"; Rec."Microsoft Published")
                {
                    ToolTip = 'Specifies that the rates come from Microsoft documentation and not from your own assumptions.';
                }
                field(CreditsPerTaskLow; CreditsPerTaskLow)
                {
                    Caption = 'Credits per Unit (Low)';
                    ToolTip = 'Specifies the lowest Copilot Credits for one unit, taken from the light range or the fixed or custom rate.';
                    AutoFormatType = 0;
                    DecimalPlaces = 0 : 2;
                    Editable = false;
                }
                field(CreditsPerTaskHigh; CreditsPerTaskHigh)
                {
                    Caption = 'Credits per Unit (High)';
                    ToolTip = 'Specifies the highest Copilot Credits for one unit, taken from the heavy range or the fixed or custom rate.';
                    AutoFormatType = 0;
                    DecimalPlaces = 0 : 2;
                    Editable = false;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Calculator: Codeunit "GSO CCE Calculator";
    begin
        Calculator.GetCreditRangePerUnit(Rec, CreditsPerTaskLow, CreditsPerTaskHigh);
    end;

    var
        CreditsPerTaskLow: Decimal;
        CreditsPerTaskHigh: Decimal;
}
