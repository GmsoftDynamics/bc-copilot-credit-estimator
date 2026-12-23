namespace GMSOFT.CopilotCreditEstimator;

/// <summary>
/// Prices and feature rates used by the estimator. All values are editable because Microsoft changes them.
/// </summary>
table 50100 "GSO CCE Setup"
{
    Caption = 'Copilot Credit Estimator Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(10; "Currency Text"; Text[10])
        {
            Caption = 'Currency';
        }
        field(11; "PAYG Price per Credit"; Decimal)
        {
            Caption = 'Pay-as-you-go Price per Credit';
            AutoFormatType = 0;
            DecimalPlaces = 2 : 5;
            MinValue = 0;
        }
        field(12; "Pack Size (Credits)"; Integer)
        {
            Caption = 'Capacity Pack Size (Credits)';
            MinValue = 0;
        }
        field(13; "Pack Price per Month"; Decimal)
        {
            Caption = 'Capacity Pack Price per Month';
            AutoFormatType = 0;
            DecimalPlaces = 2 : 2;
            MinValue = 0;
        }
        field(20; "Generative Answer Credits"; Decimal)
        {
            Caption = 'Generative Answer Credits';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(21; "Agent Action Credits"; Decimal)
        {
            Caption = 'Agent Action Credits';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(22; "MCP Tool Call Credits"; Decimal)
        {
            Caption = 'MCP Tool Call Credits';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(23; "AI Tool Basic Credits"; Decimal)
        {
            Caption = 'AI Tool Basic Credits per Response';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(24; "AI Tool Standard Credits"; Decimal)
        {
            Caption = 'AI Tool Standard Credits per Response';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(25; "AI Tool Premium Credits"; Decimal)
        {
            Caption = 'AI Tool Premium Credits per Response';
            AutoFormatType = 0;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(30; "Rates Checked On"; Date)
        {
            Caption = 'Rates Checked On';
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    /// <summary>
    /// Reads the setup record and creates it with the default prices when it doesn't exist yet.
    /// </summary>
    procedure GetOrCreate()
    begin
        if Rec.Get() then
            exit;

        Rec.Init();
        Rec.SetDefaults();
        Rec.Insert();
    end;

    /// <summary>
    /// Sets the list prices and Copilot Studio feature rates published by Microsoft, as checked on 23 December 2026.
    /// </summary>
    procedure SetDefaults()
    begin
        Rec."Currency Text" := 'USD';
        Rec."PAYG Price per Credit" := 0.01;
        Rec."Pack Size (Credits)" := 25000;
        Rec."Pack Price per Month" := 250;
        Rec."Generative Answer Credits" := 2;
        Rec."Agent Action Credits" := 5;
        Rec."MCP Tool Call Credits" := 0.1;
        Rec."AI Tool Basic Credits" := 0.1;
        Rec."AI Tool Standard Credits" := 1.5;
        Rec."AI Tool Premium Credits" := 10;
        Rec."Rates Checked On" := 20261223D;
    end;
}
