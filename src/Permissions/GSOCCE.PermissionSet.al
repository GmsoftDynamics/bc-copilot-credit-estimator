namespace GMSOFT.CopilotCreditEstimator;

permissionset 50100 "GSO CCE"
{
    Caption = 'Copilot Credit Estimator';
    Assignable = true;
    Permissions =
        tabledata "GSO CCE Setup" = RIMD,
        tabledata "GSO CCE Agent" = RIMD,
        tabledata "GSO CCE Scenario" = RIMD,
        tabledata "GSO CCE Scenario Line" = RIMD,
        table "GSO CCE Setup" = X,
        table "GSO CCE Agent" = X,
        table "GSO CCE Scenario" = X,
        table "GSO CCE Scenario Line" = X,
        codeunit "GSO CCE Calculator" = X,
        codeunit "GSO CCE Default Data" = X,
        codeunit "GSO CCE Install" = X,
        page "GSO CCE Setup" = X,
        page "GSO CCE Agents" = X,
        page "GSO CCE Agent Card" = X,
        page "GSO CCE Scenarios" = X,
        page "GSO CCE Scenario" = X,
        page "GSO CCE Scenario Subform" = X;
}
