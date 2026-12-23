namespace GMSOFT.CopilotCreditEstimator;

page 50105 "GSO CCE Scenario Subform"
{
    Caption = 'Lines';
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "GSO CCE Scenario Line";
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Agent Code"; Rec."Agent Code")
                {
                    ToolTip = 'Specifies the agent or AI tool to estimate.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies a description of the line. It is copied from the agent and you can change it.';
                }
                field(Planned; Rec.Planned)
                {
                    ToolTip = 'Specifies that the agent is not implemented yet.';
                }
                field("Monthly Volume"; Rec."Monthly Volume")
                {
                    ToolTip = 'Specifies how many units the agent handles per month, for example invoices, requests, expenses or MCP calls.';
                }
                field("Light %"; Rec."Light %")
                {
                    ToolTip = 'Specifies the share of light tasks. It is used only for agents with a complexity range.';
                    StyleExpr = MixStyle;
                }
                field("Medium %"; Rec."Medium %")
                {
                    ToolTip = 'Specifies the share of medium tasks. It is used only for agents with a complexity range.';
                    StyleExpr = MixStyle;
                }
                field("Heavy %"; Rec."Heavy %")
                {
                    ToolTip = 'Specifies the share of heavy tasks. It is used only for agents with a complexity range.';
                    StyleExpr = MixStyle;
                }
                field("Avg. Lines per Document"; Rec."Avg. Lines per Document")
                {
                    ToolTip = 'Specifies the average number of lines per document. It is used only for the comparison with the rates before January 2027.';
                }
                field("Legacy Credits"; Rec."Legacy Credits")
                {
                    ToolTip = 'Specifies the monthly Copilot Credits under the fixed rates used before January 2027.';
                }
                field("Credits Low"; Rec."Credits Low")
                {
                    ToolTip = 'Specifies the low estimate of the monthly Copilot Credits.';
                }
                field("Credits Expected"; Rec."Credits Expected")
                {
                    ToolTip = 'Specifies the midpoint between the low and the high estimate.';
                    Style = Strong;
                }
                field("Credits High"; Rec."Credits High")
                {
                    ToolTip = 'Specifies the high estimate of the monthly Copilot Credits.';
                }
                field("Actual Credits"; Rec."Actual Credits")
                {
                    ToolTip = 'Specifies the measured monthly Copilot Credits, taken from the AI consumption overview page or from telemetry event RT0055.';
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        SetMixStyle();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        MixStyle := 'Standard';
    end;

    local procedure SetMixStyle()
    var
        Agent: Record "GSO CCE Agent";
    begin
        MixStyle := 'Standard';
        if Rec."Agent Code" = '' then
            exit;
        if not Agent.Get(Rec."Agent Code") then
            exit;
        if Agent."Rate Model" <> Agent."Rate Model"::"Complexity Range" then begin
            MixStyle := 'Subordinate';
            exit;
        end;
        if Rec.GetMixTotal() <> 100 then
            MixStyle := 'Unfavorable';
    end;

    var
        MixStyle: Text;
}
