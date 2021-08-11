SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE VIEW [dbo].[V_RPT_OrderForm_Status]
as 

Select
ORF.OrderID AS [Order ID],
st.LogID AS [Log ID],
st.LogDate AS [Date Modified],
st.OriginalValue AS [Initial Value],
st.CurrentValue AS [Current Value],
u.Firstname + ' ' + u.Surname [Modified By],
ORF.FromCompany AS [From Company]
--E.Company AS [Entity]
 from orderForm ORF
LEFT JOIN(SELECT * FROM Entity)E ON E.EntityID = ORF.EntityID
LEFT JOIN(SELECT LogDate, LogID, UserID, OriginalValue, CurrentValue, OrderID FROM StatusLog)st ON st.OrderID = ORF.OrderID
LEFT JOIN(SELECT * FROM users)u On u.UserID = ST.UserID
--Order by ORF.OrderID


GO