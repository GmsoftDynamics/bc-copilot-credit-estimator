namespace GMSOFT.CopilotCreditEstimator;

page 50100 "GSO CCE Setup"
{
    Caption = 'Copilot Credit Estimator Setup';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "GSO CCE Setup";
    InsertAllowed = false;
    DeleteAllowed = false;
    AdditionalSearchTerms = 'copilot credits,agent cost,ai billing';

    layout
    {
        area(Content)
        {
            group(Prices)
            {
                Caption = 'Credit Prices';

                field("Currency Text"; Rec."Currency Text")
                {
                    ToolTip = 'Specifies the currency label shown next to the estimated cost. The estimator does not convert currencies.';
                }
                field("PAYG Price per Credit"; Rec."PAYG Price per Credit")
                {
                    ToolTip = 'Specifies the pay-as-you-go price of one Copilot Credit.';
                }
                field("Pack Size (Credits)"; Rec."Pack Size (Credits)")
                {
                    ToolTip = 'Specifies how many Copilot Credits one prepaid capacity pack contains per month.';
                }
                field("Pack Price per Month"; Rec."Pack Price per Month")
                {
                    ToolTip = 'Specifies the monthly price of one prepaid capacity pack.';
                }
                field("Rates Checked On"; Rec."Rates Checked On")
                {
                    ToolTip = 'Specifies the date when the prices and rates were last checked against the Microsoft documentation.';
                }
            }
            group(FeatureRates)
            {
                Caption = 'Feature Rates for Custom Agents';

                field("Generative Answer Credits"; Rec."Generative Answer Credits")
                {
                    ToolTip = 'Specifies the Copilot Credits charged for one generative answer.';
                }
                field("Agent Action Credits"; Rec."Agent Action Credits")
                {
                    ToolTip = 'Specifies the Copilot Credits charged for one agent action.';
                }
                field("MCP Tool Call Credits"; Rec."MCP Tool Call Credits")
                {
                    ToolTip = 'Specifies the Copilot Credits charged for one MCP tool call.';
                }
                field("AI Tool Basic Credits"; Rec."AI Tool Basic Credits")
                {
                    ToolTip = 'Specifies the Copilot Credits charged for one response of a basic text and generative AI tool, for example GPT-4.1-mini on Business Central AI resources.';
                }
                field("AI Tool Standard Credits"; Rec."AI Tool Standard Credits")
                {
                    ToolTip = 'Specifies the Copilot Credits charged for one response of a standard text and generative AI tool, for example GPT-4.1 on Business Central AI resources.';
                }
                field("AI Tool Premium Credits"; Rec."AI Tool Premium Credits")
                {
                    ToolTip = 'Specifies the Copilot Credits charged for one response of a premium (reasoning) text and generative AI tool.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LoadDefaults)
            {
                Caption = 'Load Default Rates';
                ToolTip = 'Reset the prices and reload the agent rates that Microsoft published for January 2027. Agents that you added yourself are kept.';
                Image = Refresh;

                trigger OnAction()
                var
                    DefaultData: Codeunit "GSO CCE Default Data";
                begin
                    if not Confirm(ResetQst, false) then
                        exit;

                    DefaultData.LoadDefaults(true);
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            actionref(LoadDefaults_Promoted; LoadDefaults)
            {
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.GetOrCreate();
    end;

    var
        ResetQst: Label 'This overwrites the prices and the Microsoft agent rates with the defaults. Do you want to continue?';
}
