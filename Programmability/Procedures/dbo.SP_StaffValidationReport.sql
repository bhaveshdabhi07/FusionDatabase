SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_StaffValidationReport]
AS
/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     29/10/2025
Last modified by  :     
Last modified     :     
Comments		  :		Changed c# code to Procedure
***************************************************************************/
BEGIN
    SET NOCOUNT ON;

    SELECT
        sd.StaffDetailsID,
        sd.StaffNum,
        sd.IDNumber,
        sd.Firstname,
        sd.Surname,
        sd.EmailAddress,
        sd.TelNumber1,
        sd.DepartmentID,
        sd.JobDepartment,
        sd.MedicalAdditional1,
        sd.MedicalAdditional2,
        bd.BankID,
        bd.AccountHolderName,
        bd.AccountNumber,
        bd.AccountTypeID,
        bd.Branch,
        bd.BrandCode,
        bd.SwiftCode,
        bd.IBANNumber,
        od.FromDate,
        sanc.PermitValue AS SancNo,
        sanc.ExpiryDate AS SancExpiryDate,
        pr.PermitValue AS PermitNo,
        pr.ExpiryDate AS PermitExpiryDate,
        ind.PermitValue AS IndemnityNo,
        ind.ExpiryDate AS IndemnityExpiryDate
    FROM StaffDetails sd
    INNER JOIN Onboarding ob
        ON ob.StaffDetailID = sd.StaffDetailsID
        AND ISNULL(ob.IsConverted,0) != 1
    LEFT JOIN StaffBankDetails bd
        ON bd.StaffDetailID = sd.StaffDetailsID
    LEFT JOIN OtherDetails od
        ON od.StaffDetailId = sd.StaffDetailsID
    LEFT JOIN (
        SELECT sp.StaffDetailID, pm.PermitValue, pm.ExpiryDate
        FROM Permit pm
        INNER JOIN StaffDetailsPermit sp ON sp.PermitID = pm.ID
        INNER JOIN Lookup cl ON cl.LookupID = pm.PermitTypeID
        WHERE cl.Class = 'StaffPermitType' AND cl.Value = 'Sanc'
    ) sanc ON sanc.StaffDetailID = sd.StaffDetailsID
    LEFT JOIN (
        SELECT sp.StaffDetailID, pm.PermitValue, pm.ExpiryDate
        FROM Permit pm
        INNER JOIN StaffDetailsPermit sp ON sp.PermitID = pm.ID
        INNER JOIN Lookup cl ON cl.LookupID = pm.PermitTypeID
        WHERE cl.Class = 'StaffPermitType' AND cl.Value = 'Permit'
    ) pr ON pr.StaffDetailID = sd.StaffDetailsID
    LEFT JOIN (
        SELECT sp.StaffDetailID, pm.PermitValue, pm.ExpiryDate
        FROM Permit pm
        INNER JOIN StaffDetailsPermit sp ON sp.PermitID = pm.ID
        INNER JOIN Lookup cl ON cl.LookupID = pm.PermitTypeID
        WHERE cl.Class = 'StaffPermitType' AND cl.Value = 'Indemnity'
    ) ind ON ind.StaffDetailID = sd.StaffDetailsID
    WHERE (
            sd.StaffNum IS NULL OR
            sd.IDNumber IS NULL OR
            sd.Firstname IS NULL OR
            sd.Surname IS NULL OR
            sd.EmailAddress IS NULL OR
            sd.DepartmentID IS NULL OR
            sd.JobDepartment IS NULL OR
            sd.MedicalAdditional1 IS NULL OR
            sd.MedicalAdditional2 IS NULL OR
            bd.StaffDetailID IS NULL OR
            bd.BankID IS NULL OR
            bd.AccountNumber IS NULL OR
            bd.AccountHolderName IS NULL OR
            sanc.StaffDetailID IS NULL OR sanc.PermitValue IS NULL OR sanc.ExpiryDate IS NULL OR
            pr.StaffDetailID IS NULL OR pr.PermitValue IS NULL OR pr.ExpiryDate IS NULL OR
            ind.StaffDetailID IS NULL OR ind.PermitValue IS NULL OR ind.ExpiryDate IS NULL
        )
    ORDER BY sd.Surname, sd.Firstname;
END;
GO