SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE VIEW [dbo].[V_RPT_RiskAssessment_Status]
as 

Select
RA.AssessmentID AS [Assessment ID],
st.LogID AS [Log ID],
st.LogDate AS [Date Modified],
st.OriginalValue AS [Initial Value],
st.CurrentValue AS [Current Value],
u.Firstname + ' ' + u.Surname [Modified By],
E.Company AS [Company]
 from Risk_assessment RA
LEFT JOIN(SELECT * FROM Entity)E ON E.EntityID = RA.EntityID
LEFT JOIN(SELECT LogDate, LogID, UserID, OriginalValue, CurrentValue, OrderID FROM StatusLog)st ON st.OrderID = RA.OrderID
LEFT JOIN(SELECT * FROM users)u On u.UserID = ST.UserID
--Order by ORF.OrderID


GO