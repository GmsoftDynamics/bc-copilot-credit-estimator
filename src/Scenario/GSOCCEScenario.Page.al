namespace GMSOFT.CopilotCreditEstimator;

page 50104 "GSO CCE Scenario"
{
    Caption = 'Copilot Credit Scenario';
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GSO CCE Scenario";

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("Code"; Rec."Code")
                {
                    ToolTip = 'Specifies the code of the scenario.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies what the scenario covers, for example a customer and a month.';
                }
            }
            part(Lines; "GSO CCE Scenario Subform")
            {
                Caption = 'Agents';
                SubPageLink = "Scenario Code" = field("Code");
                UpdatePropagation = Both;
            }
            group(Credits)
            {
                Caption = 'Copilot Credits per Month';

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
                field("Planned Credits Expected"; Rec."Planned Credits Expected")
                {
                    ToolTip = 'Specifies the part of the expected credits that comes from agents that are not implemented yet.';
                }
                field("Actual Credits"; Rec."Actual Credits")
                {
                    ToolTip = 'Specifies the measured monthly Copilot Credits that were entered on the lines.';
                }
            }
            group(Cost)
            {
                Caption = 'Cost per Month';

                field(CurrencyText; CurrencyText)
                {
                    Caption = 'Currency';
                    ToolTip = 'Specifies the currency of the cost fields, taken from the setup.';
                    Editable = false;
                }
                field(CostLow; CostLow)
                {
                    Caption = 'Pay-as-you-go (Low)';
                    ToolTip = 'Specifies the pay-as-you-go cost of the low estimate.';
                    AutoFormatType = 0;
                    DecimalPlaces = 2 : 2;
                    Editable = false;
                }
                field(CostExpected; CostExpected)
                {
                    Caption = 'Pay-as-you-go (Expected)';
                    ToolTip = 'Specifies the pay-as-you-go cost of the expected estimate.';
                    AutoFormatType = 0;
                    DecimalPlaces = 2 : 2;
                    Editable = false;
                    Style = Strong;
                }
                field(CostHigh; CostHigh)
                {
                    Caption = 'Pay-as-you-go (High)';
                    ToolTip = 'Specifies the pay-as-you-go cost of the high estimate. Use this value for the spending limit.';
                    AutoFormatType = 0;
                    DecimalPlaces = 2 : 2;
                    Editable = false;
                }
                field(PacksNeeded; PacksNeeded)
                {
                    Caption = 'Packs for Expected';
                    ToolTip = 'Specifies how many prepaid capacity packs cover the expected estimate without any pay-as-you-go.';
                    Editable = false;
                }
                field(PacksOnlyCost; PacksOnlyCost)
                {
                    Caption = 'Packs Only (Expected)';
                    ToolTip = 'Specifies the cost when the expected estimate is fully covered by prepaid capacity packs. Unused credits in a pack do not roll over.';
                    AutoFormatType = 0;
                    DecimalPlaces = 2 : 2;
                    Editable = false;
                }
                field(CheapestCost; CheapestCost)
                {
                    Caption = 'Cheapest Mix (Expected)';
                    ToolTip = 'Specifies the lowest cost for the expected estimate when prepaid packs are combined with pay-as-you-go for the overage.';
                    AutoFormatType = 0;
                    DecimalPlaces = 2 : 2;
                    Editable = false;
                }
                field(CheapestPacks; CheapestPacks)
                {
                    Caption = 'Packs in Cheapest Mix';
                    ToolTip = 'Specifies how many prepaid capacity packs the cheapest mix contains. Zero means pay-as-you-go only.';
                    Editable = false;
                }
                field(LegacyCost; LegacyCost)
                {
                    Caption = 'Pay-as-you-go (before January 2027)';
                    ToolTip = 'Specifies the pay-as-you-go cost under the fixed rates used before January 2027.';
                    AutoFormatType = 0;
                    DecimalPlaces = 2 : 2;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Recalculate)
            {
                Caption = 'Recalculate';
                ToolTip = 'Recalculate all lines with the current agent rates and prices.';
                Image = Calculate;

                trigger OnAction()
                var
                    Calculator: Codeunit "GSO CCE Calculator";
                begin
                    Calculator.RecalculateScenario(Rec."Code");
                    CurrPage.Update(false);
                end;
            }
        }
        area(Navigation)
        {
            action(Agents)
            {
                Caption = 'Agents and Rates';
                ToolTip = 'View or edit the agents and their Copilot Credit rates.';
                Image = Setup;
                RunObject = page "GSO CCE Agents";
            }
        }
        area(Promoted)
        {
            actionref(Recalculate_Promoted; Recalculate)
            {
            }
            actionref(Agents_Promoted; Agents)
            {
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        UpdateCost();
    end;

    local procedure UpdateCost()
    var
        Setup: Record "GSO CCE Setup";
        Calculator: Codeunit "GSO CCE Calculator";
    begin
        Setup.GetOrCreate();
        CurrencyText := Setup."Currency Text";

        Rec.CalcFields("Credits Low", "Credits High", "Credits Expected", "Legacy Credits");
        CostLow := Calculator.GetPayAsYouGoCost(Rec."Credits Low");
        CostExpected := Calculator.GetPayAsYouGoCost(Rec."Credits Expected");
        CostHigh := Calculator.GetPayAsYouGoCost(Rec."Credits High");
        LegacyCost := Calculator.GetPayAsYouGoCost(Rec."Legacy Credits");
        PacksNeeded := Calculator.GetPacksNeeded(Rec."Credits Expected");
        PacksOnlyCost := Calculator.GetPacksOnlyCost(Rec."Credits Expected");
        CheapestCost := Calculator.GetCheapestMixCost(Rec."Credits Expected", CheapestPacks);
    end;

    var
        CurrencyText: Text[10];
        CostLow: Decimal;
        CostExpected: Decimal;
        CostHigh: Decimal;
        LegacyCost: Decimal;
        PacksOnlyCost: Decimal;
        CheapestCost: Decimal;
        PacksNeeded: Integer;
        CheapestPacks: Integer;
}
