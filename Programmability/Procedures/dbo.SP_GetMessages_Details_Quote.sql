SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GetMessages_Details_Quote]
(@UserID int)
as


--Created by         :      Freddy Schlechter
--Created date             :      2019/05/14 19:26
--Last modified by   :      Bhavesh Dabhi
--Last modified            :      2020/11/23 11:00
--Comments			 :		Resolved quote notification issue

SELECT 
	CEM.DocID,
	E.Company AS [ClientName],
	EC.FirstName + ' ' + EC.Surname AS AttentionName,
	CAST(CED.[TotalEx] as varchar) AS TotalExclVat,
	CEM.EndDate AS ExpiryDate,
	U.FirstName + ' ' + U.Surname AS SalesRepName,
	CEM.Descr AS Descr
FROM COST_ESTIMATE_MASTER CEM
	Left Join (Select DocID,Sum(priceEx * Qty) AS [TotalEx] From COST_ESTIMATE_DETAIL Group By DocID) CED
		On CEM.DocID = CED.DocID
	Left Join Entity E
		ON E.EntityID = CEM.EntityID
	Left Join EntityContact EC
		ON EC.EntityContactID = CEM.AttentionOf
	Left Join Users U
		ON U.UserID = CEM.SalesRepID
WHERE  CEM.SalesRepID = @UserID
	AND DocStatus Not in ('Accepted', 'Rejected', 'Expired')
	AND DATEADD(Day,-5,CEM.EndDate) <= GetDate()
	AND CEM.EndDate !< GetDate()
GO