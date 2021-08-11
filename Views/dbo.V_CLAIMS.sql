SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_CLAIMS]
AS
SELECT Distinct AccExpenseClaimID,AccExpenseClaimID as [ExpenseID],s.StaffID as [IncurredByID],[Incurred By] as [IncurredBy],[ForAttentionOf],s2.StaffID as [AttentionOfID],
Convert(varchar, AEC.DateCreated, 111) as [DateCreated],convert(varchar,Datepaid,103) as [DatePaid],
DocStatus as [ClaimStatus], PaymentRef, S3.PaidBy,  AEC.FromAccount as [FromAccountID],Acc.AccName as[AccountName],
cast(AE.totalEx as money) as [TotalExVAT],
cast(AE.totalVAT as money) as [TotalVAT],
cast(AE.totalinc as money) as [TotalInclVAT]
FROM ACCExpenseClaim AEC
LEFT JOIN (SELECT StaffID, Firstname + ' ' + Surname as [Incurred By] FROM Staff) s
ON AEC.IncurredBy = S.Staffid
LEFT JOIN (SELECT StaffID, Firstname + ' ' + Surname as [ForAttentionOf] FROM Staff) s2
ON AEC.AttentionOf = S2.Staffid
LEFT JOIN (SELECT StaffID, Firstname + ' ' + Surname as [PaidBy] FROM Staff) s3
ON AEC.PaidBy = S3.Staffid
LEFT JOIN (SELECT ExpenseClaimID, sum(totalex) as [TotalEx], sum(TotalVat) as [TotalVAT],Sum(totalInc) as [TotalInc] FROM AccExpenses Group by ExpenseClaimID) AE
ON AEC.AccExpenseClaimID = AE.ExpenseClaimID
LEFT JOIN (SELECT * from AccExpenses) AE2
ON AEC.accExpenseClaimID  = AE2.ExpenseClaimID
LEFT JOIN (SELECT Entityid, company from Entity) E
ON AE2.Entityid = E.Entityid
LEFT JOIN (SELECT BankAccountID, AccName, AccountNo from accBankAccount) Acc
ON AEC.FromAccount = Acc.BankAccountID

GO