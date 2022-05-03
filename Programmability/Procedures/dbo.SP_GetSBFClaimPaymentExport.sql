SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetSBFClaimPaymentExport]
(
@ClaimIDs NVARCHAR(MAX)
)
AS
----------------------------------------------------------
--Created By : Bhavesh Dabhi
--Created Date : 2021-04-16
--Modified By : 
--Modified Date : 
--Comments : 
----------------------------------------------------------

BEGIN

Select
cm.ClaimID,
m.MemberNo,
(CASE WHEN cp.PaymentTo = 'Member' THEN ec.FirstName + ' ' + ec.Surname ELSE p.PracticeName END) as RecipientName,
(CASE WHEN cp.PaymentTo = 'Member' THEN m.AccountNumber ELSE p.AccountNumber END) as RecipientAccount,
(CASE WHEN cp.PaymentTo = 'Member' THEN mat.Value ELSE pat.Value END) as RecipientAccountType,
(CASE WHEN cp.PaymentTo = 'Member' THEN m.BranchNo ELSE p.BranchNo END) as BranchCode,
ISNULL(cp.PaymentAmount,0) as Amount,
(CASE WHEN cp.PaymentTo = 'Member' THEN m.MemberNo + ' ' + mt.Value ELSE p.PractitionerCode + ' ' + mt.Value END) as OwnReference,
convert(varchar,cm.ClaimID) + ' SBF' as RecipientReference,
cp.PaymentTo
From SBF_CLAIM_MASTER cm
Left Join Member m on cm.MemberID = m.MemberID
Left Join EntityContact ec on m.EntityContactID = ec.EntityContactID
Left Join Lookup mat on m.AccountType = mat.LookupID
Left Join Practitioner p on cm.PractitionerID = p.PractitionerID
Left Join Lookup pat on p.AccountType = pat.LookupID
Left Join Lookup mt on p.MedicalTypeID = mt.LookupID
LEFT JOIN SBF_CLAIM_PAYMENT cp on cm.ClaimID = cp.ClaimID
Where (CharIndex(',' + convert(varchar,cm.ClaimID) +',' ,  ',' + @ClaimIDs + ',') > 0)
AND cp.ClaimPaymentID IS NOT NULL AND cp.PaymentTo IS NOT NULL
END
GO