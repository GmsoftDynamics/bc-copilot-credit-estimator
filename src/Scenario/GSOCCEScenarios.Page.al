namespace GMSOFT.CopilotCreditEstimator;

page 50103 "GSO CCE Scenarios"
{
    Caption = 'Copilot Credit Scenarios';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "GSO CCE Scenario";
    CardPageId = "GSO CCE Scenario";
    Editable = false;
    AdditionalSearchTerms = 'copilot credits,agent cost,ai billing,estimate agents';

    layout
    {
        area(Content)
        {
            repeater(Scenarios)
            {
                field("Code"; Rec."Code")
                {
                    ToolTip = 'Specifies the code of the scenario.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies what the scenario covers, for example a customer and a month.';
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
                    ToolTip = 'Specifies the measured monthly Copilot Credits that were entered on the lines.';
                }
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            action(Agents)
            {
                Caption = 'Agents and Rates';
                ToolTip = 'View or edit the agents and their Copilot Credit rates.';
                Image = Setup;
                RunObject = page "GSO CCE Agents";
            }
            action(Setup)
            {
                Caption = 'Setup';
                ToolTip = 'View or edit the credit prices and feature rates.';
                Image = Setup;
                RunObject = page "GSO CCE Setup";
            }
        }
        area(Promoted)
        {
            actionref(Agents_Promoted; Agents)
            {
            }
            actionref(Setup_Promoted; Setup)
            {
            }
        }
    }
}
