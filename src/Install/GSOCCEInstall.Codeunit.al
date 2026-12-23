namespace GMSOFT.CopilotCreditEstimator;

codeunit 50102 "GSO CCE Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        DefaultData: Codeunit "GSO CCE Default Data";
    begin
        DefaultData.LoadDefaults(false);
    end;
}
