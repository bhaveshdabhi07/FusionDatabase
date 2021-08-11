SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[V_QUOTES]
AS
SELECT
	CONVERT(varchar,CEM.DocID) AS [DocID]
	,LEFT('00000000', 8- len(CASE WHEN ISNULL(CEM.Revision,0) > 0 THEN ISNULL(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END)) + CONVERT(varchar,CASE WHEN ISNULL(CEM.Revision,0) > 0 THEN ISNULL(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END) AS [DocNo]
	,CEM.Revision,D.Value AS [Division]
	,CASE ISNULL(CEM.UseEC, 0) WHEN 1 THEN ISNULL(EC.AccountNum,EC.EntityContactID) ELSE ISNULL(E.Accountnum,E.EntityID) END AS [Account]
	,CASE ISNULL(CEM.UseEC, 0) WHEN 1 THEN EC.Client ELSE E.Company END AS [Client]
	,Att.[Attn.] AS [Attn]
	,Att.Email
	,Att.Phone1 AS [Phone]
	,Att.Cell
	,Att.Fax
	,US.[Sales Consultant] AS [SalesConsultant]
	,USS.Email AS SalesConsEmail
	,ConE.[Consultant]
	,CEM.Descr AS [Description]
	,CONVERT(Varchar, CEM.DateCreated,111) AS [Created]
	,CONVERT(Varchar, CEM.StartDate,111) AS [DocDate]
	,CEM.DocStatus AS [Status]
	,U.[Created By] AS [CreatedBy]
	,CEM.Currency
	,CEM.ROE AS [ROE]
	,CAST([Est. Cost] / ISNULL(CEM.ROE,1) AS MONEY) AS [EstCost]
	,CAST ([Total Ex. VAT] / ISNULL(CEM.ROE,1) AS MONEY) AS [TotalExVAT]
	,CAST([Total Incl. VAT] / ISNULL(CEM.ROE,1) AS MONEY ) AS [TotalInclVAT]
	,CONVERT(varchar,daterevised,111) AS [DateRevised]
	,CEM.ClientPO
	,CEM.DivisionID
	,CEM.SalesRepID
	,CEM.EntityID
	,GroupID
	,CEM.AttentionOf
	,CEM.ProjectID
	,CEM.DocStatus
	,CEM.PipelineStatus
	,CEM.PipelineLeadFromId
	,CEM.PipelineReasonID
	,CEM.PipelineProbability
	,CEM.Memo
	,CEM.QuoteAccepted
	,CEM.OrderNumber
	,CEM.FullName
	,CEM.SignOffDate
	,CEM.Designation
	,CEM.Fnumber
	,CEM.[Signature]
	,EA.Address1
	,EA.Address2
	,EA.Address3
	,B.Banking
FROM Cost_Estimate_Master CEM
LEFT JOIN Lookup D
ON CEM.DivisionID = D.LookupID
LEFT JOIN (SELECT Company, EntityID, salesconsid, AccountNum FROM Entity) E
ON CEM.Entityid = E.Entityid AND ISNULL(CEM.UseEC,0) = 0
LEFT JOIN (SELECT ISNULL(Firstname,'') + ' ' + ISNULL(surname,'') AS [Client], EntityContactID,SalesConsID, AccountNum FROM EntityContact) EC
ON CEM.Entityid = EC.EntityContactid AND ISNULL(CEM.UseEC,0) = 1
LEFT JOIN (SELECT ISNULL(firstname,'') + ' ' + ISNULL(surname,'') AS [Created By], UserID From Users) U
ON CEM.CreatedBy = U.UserID
LEFT JOIN (SELECT DocID, SUM(CostPriceEx * Qty ) AS [Est. Cost], SUM(PriceEx * qty * ((100 - ISNULL(discperc,0)) /100)) AS [Total Ex. VAT], SUM((PriceEx * qty * ((100 - ISNULL(discperc,0)) /100)) * (TAX /100 + 1)) AS [Total Incl. VAT] FROM Cost_Estimate_Detail  WHERE ISNULL(componentOfLineID,0) = 0  Group By DocID) CED
ON CEM.DocID = CED.DocID
LEFT JOIN (SELECT userid, StaffID, ISNULL(Firstname,'') +  ' ' + ISNULL(Surname,'') AS [Sales Consultant], Email FROM USERS ) US
ON CEM.SalesRepID = US.UserID
LEFT JOIN (SELECT StaffID, Email FROM Staff ) USS
ON USS.StaffID = US.StaffID
LEFT JOIN (SELECT Entitycontactid, ISNULL(firstname,'') + ' ' + ISNULL(Surname,'') AS [Attn.], Email, Phone1, Cell, Fax FROM  EntityContact) Att
ON Att.EntityContactid = CEM.AttentionOf
LEFT JOIN (SELECT StaffID, ISNULL(Firstname,'') + ' ' + ISNULL(Surname,'') AS [Consultant] FROM Staff) ConEC ON  EC.SalesConsID= ConEC.StaffID
LEFT JOIN (SELECT StaffID, ISNULL(Firstname,'') + ' ' + ISNULL(Surname,'') AS [Consultant] FROM Staff) ConE ON E.salesconsid =ConE.StaffID
LEFT JOIN EntityGroup g ON g.EntityID = E.EntityID
LEFT JOIN ( SELECT * FROM EntityAddress WHERE addresstype like '%Postal%') EA ON E.EntityID = EA.Entityid
LEFT JOIN (SELECT DivisionID, Banking From AccDocumentSetup) B ON B.DivisionID = CEM.DivisionID
GO