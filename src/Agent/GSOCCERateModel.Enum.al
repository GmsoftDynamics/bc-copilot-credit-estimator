namespace GMSOFT.CopilotCreditEstimator;

/// <summary>
/// How the Copilot Credits of one task of an agent are worked out.
/// </summary>
enum 50100 "GSO CCE Rate Model"
{
    Extensible = true;

    value(0; "Complexity Range")
    {
        Caption = 'Complexity Range';
    }
    value(1; "Fixed per Unit")
    {
        Caption = 'Fixed per Unit';
    }
    value(2; "Custom Steps")
    {
        Caption = 'Custom Steps';
    }
}
