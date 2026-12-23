namespace GMSOFT.CopilotCreditEstimator;

page 50102 "GSO CCE Agent Card"
{
    Caption = 'Copilot Credit Agent';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GSO CCE Agent";

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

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
                    ToolTip = 'Specifies how the Copilot Credits of one task are worked out: a published light, medium and heavy range, a fixed rate per unit, or the steps of a custom agent.';

                    trigger OnValidate()
                    begin
                        CurrPage.Update(true);
                    end;
                }
                field(Planned; Rec.Planned)
                {
                    ToolTip = 'Specifies that the agent is not implemented yet and the estimate is made before development.';
                }
                field("Microsoft Published"; Rec."Microsoft Published")
                {
                    ToolTip = 'Specifies that the rates come from Microsoft documentation and not from your own assumptions.';
                }
                field("Source URL"; Rec."Source URL")
                {
                    ToolTip = 'Specifies the web page where the rates were taken from.';
                }
            }
            group(ComplexityRange)
            {
                Caption = 'Complexity Range (Credits per Unit)';
                Visible = Rec."Rate Model" = Rec."Rate Model"::"Complexity Range";

                field("Light Low Credits"; Rec."Light Low Credits")
                {
                    ToolTip = 'Specifies the low end of the Copilot Credits for a light task.';
                }
                field("Light High Credits"; Rec."Light High Credits")
                {
                    ToolTip = 'Specifies the high end of the Copilot Credits for a light task.';
                }
                field("Medium Low Credits"; Rec."Medium Low Credits")
                {
                    ToolTip = 'Specifies the low end of the Copilot Credits for a medium task.';
                }
                field("Medium High Credits"; Rec."Medium High Credits")
                {
                    ToolTip = 'Specifies the high end of the Copilot Credits for a medium task.';
                }
                field("Heavy Low Credits"; Rec."Heavy Low Credits")
                {
                    ToolTip = 'Specifies the low end of the Copilot Credits for a heavy task.';
                }
                field("Heavy High Credits"; Rec."Heavy High Credits")
                {
                    ToolTip = 'Specifies the high end of the Copilot Credits for a heavy task.';
                }
            }
            group(FixedRate)
            {
                Caption = 'Fixed Rate';
                Visible = Rec."Rate Model" = Rec."Rate Model"::"Fixed per Unit";

                field("Fixed Credits per Unit"; Rec."Fixed Credits per Unit")
                {
                    ToolTip = 'Specifies the Copilot Credits charged for one unit, for example 0.1 for one MCP tool call.';
                }
            }
            group(CustomSteps)
            {
                Caption = 'Custom Agent Steps per Task';
                Visible = Rec."Rate Model" = Rec."Rate Model"::"Custom Steps";

                field("Gen. Answers per Task"; Rec."Gen. Answers per Task")
                {
                    ToolTip = 'Specifies how many generative answers the agent produces for one task, for example reading an email or writing a reply.';
                }
                field("Agent Actions per Task"; Rec."Agent Actions per Task")
                {
                    ToolTip = 'Specifies how many agent actions one task needs, for example creating or updating a document.';
                }
                field("MCP Calls per Task"; Rec."MCP Calls per Task")
                {
                    ToolTip = 'Specifies how many MCP tool calls one task needs.';
                }
                field("AI Basic Resp. per Task"; Rec."AI Basic Resp. per Task")
                {
                    ToolTip = 'Specifies how many basic model responses one task needs, for example GPT-4.1-mini on Business Central AI resources.';
                }
                field("AI Std. Resp. per Task"; Rec."AI Std. Resp. per Task")
                {
                    ToolTip = 'Specifies how many standard model responses one task needs, for example GPT-4.1 on Business Central AI resources.';
                }
                field("AI Prem. Resp. per Task"; Rec."AI Prem. Resp. per Task")
                {
                    ToolTip = 'Specifies how many premium (reasoning) model responses one task needs.';
                }
                field("Uncertainty %"; Rec."Uncertainty %")
                {
                    ToolTip = 'Specifies the percentage added on top of the calculated credits to get the high estimate. Use a generous value until you have measured the agent in a sandbox.';
                }
            }
            group(Legacy)
            {
                Caption = 'Rates before January 2027';

                field("Legacy Base Credits"; Rec."Legacy Base Credits")
                {
                    ToolTip = 'Specifies the fixed Copilot Credits per unit under the billing model used before January 2027. It is used only to compare old and new cost.';
                }
                field("Legacy Credits per Line"; Rec."Legacy Credits per Line")
                {
                    ToolTip = 'Specifies the Copilot Credits per document line under the billing model used before January 2027.';
                }
            }
        }
    }
}
