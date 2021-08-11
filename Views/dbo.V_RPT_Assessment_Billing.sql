SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_RPT_Assessment_Billing]
AS
SELECT 
	--RiskAssessmentID, 
	convert(varchar(7),RAN.[Date], 120) + '/' +
	SUBSTRING('0000000', 1,(len('0000000')-len(RAN.number))) +
	convert(varchar,RAN.number) + '/'+ RAN.Prefix As [Assessment No],
	ISNULL(RAM.AssessmentTypeName,'') as [Type],
	ISNULL(RBT.TemplateName,'') as [Billing Template],
	ISNULL(LS.Value,'') as [Status], 
	Convert(varchar,RAM.SurveyDate,111) as [Survey Date], 
	ISNULL(E.VendorNumber,'') as [Policy],
	ISNULL(E.Company,'') as [Client],
	ISNULL(EC.Title, '') as [Title],
	ISNULL(EC.Initials, '') as [Initials],
	ISNULL(EC.Name, '') as [Contact Name],
	ISNULL(EC.Surname, '') as [Contact Surname],
	ISNULL(S.[Surveyor], '') as [Qantifier],
	CAST(ISNULL(ORD.contentssuminsured, 0) as MONEY) as [Sum Insured],
	CAST(isnull(RAM.TotalValue,0) as MONEY) as [Assessment Total],
	CAST(SUM(CAST (
	CASE 
	WHEN isnull(RBI.HasBreakPoint,0) = 0 
	THEN 
		--No Breakpoint
		isnull(RBI.MinValue ,0)
	ELSE 
		--Has breakpoint
		CASE WHEN isnull(RAM.TotalValue,0) < isnull(BreakPointValue,0) 
		THEN
			--Value less than breakpoint
			isnull(RBI.MinValue ,0)	
		ELSE
			--Value more than breakpoint
			CASE WHEN isnull(BreakPointType,0) =1 
			THEN
				--Increasing at a ratio
				CASE WHEN isnull(RBI.MinValue ,0)	+ (((isnull(RAM.TotalValue,0) - isnull(BreakPointValue,0)) / isnull(AfterBreakPointPer,1)) * isnull(AfterBreakPointRate,0)) > isnull(RBI.MaxValue,0)
				THEN
					isnull(RBI.MaxValue,0)
				ELSE
					isnull(RBI.MinValue ,0)	+ (((isnull(RAM.TotalValue,0) - isnull(BreakPointValue,0)) / isnull(AfterBreakPointPer,1)) * isnull(AfterBreakPointRate,0))
				END
			ELSE
				--Specific set price 
				CASE WHEN isnull(RBI.SetValue ,0) > isnull(RBI.MaxValue,0)
				THEN
					isnull(RBI.MaxValue,0)
				ELSE
					isnull(RBI.SetValue ,0)
				END
			END
		END
	END
	AS Money))AS MONEY) as [Billable Amount],
	DM.DocNo as [Invoice No.],
	Cast(ISNULL(DD.Invoiced,0) as money) as [Invoiced Amount],
	ISNULL(INS.Company,'') as [Insurer],
	ISNULL(BR.Company, '') as [Broker],
	ISNULL(SC.[Consultant],'') as [Requested By],
	DATENAME(MONTH, RAM.SurveyDate) as [Month],
	YEAR(RAM.SurveyDate) as [Year],
	CAST(SUM(ISNULL(Fee.Fee, 0)) as MONEY) as [Fee],
	Fee.StockDescription as [Fee Type]
FROM Risk_Assessment_Master RAM
LEFT JOIN (SELECT * FROM Risk_Assessment) RA
	ON RAM.AssessmentID = RA.AssessmentID
LEFT JOIN (SELECT EntityID, Company, VendorNumber FROM Entity) E
	ON RA.Entityid = E.EntityID
LEFT JOIN (SELECT isnull(Firstname,'') as [Name], isnull(Surname,'') as [Surname], Initials, Title, EntityContactID FROM EntityContact) EC
	ON RA.EntityContactID = EC.EntityContactID
LEFT JOIN (SELECT * FROM Risk_Bill_Template) RBT
	ON RAM.BillTemplateID = RBT.BillTemplateID
LEFT JOIN (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [Surveyor] FROM Staff ) S
	ON RAM.SurveyorID = S.StaffID
LEFT JOIN (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [Consultant] FROM Staff ) SC
	ON RAM.ConsultantID = SC.StaffID	
LEFT JOIN (SELECT * FROM Lookup where class = 'AssessmentStatus') LS
	ON RAM.StatusID = LS.LookupID
LEFT JOIN (SELECT * FROM Risk_Bill_Item ) RBI
	ON RAM.BillTemplateID = RBI.BillTemplateID
LEFT JOIN (SELECT DocID, DocNo FROM DEBTOR_MASTER where DocType = 'Invoice') DM
	ON RAM.InvoiceDocID = DM.DocID
LEFT JOIN (SELECT DocID, sum(isnull(Qty,0) * isnull(PriceEx,0)) as [Invoiced] FROM DEBTOR_DETAIL GROUP BY DocID) DD
	ON DM.DocID = DD.DocID
LEFT JOIN (Select EntityID, Company FROM Entity) INS ON INS.EntityID = RAM.InsurerID 
LEFT JOIN (Select EntityID, Company FROM Entity) BR ON BR.EntityID = RAM.BrokerID 
LEFT JOIN (SELECT EntityID, Company FROM Entity) Req ON Req.EntityID = RAM.RequestedBy
LEFT JOIN  Risk_AssessmentNo RAN ON RAN.RiskAssessmentID = RAM.RiskAssessmentID
LEFT JOIN (SELECT OrderID, contentssuminsured FROM OrderForm) ORD ON ORD.OrderID = RAM.OrderID 
LEFT JOIN (SELECT
	CASE 
	WHEN isnull(RBI.HasBreakPoint,0) = 0 
	THEN 
		--No Breakpoint
		isnull(RBI.MinValue ,0)
	ELSE 
		--Has breakpoint
		CASE WHEN isnull(RAM.TotalValue,0) < isnull(BreakPointValue,0) 
		THEN
			--Value less than breakpoint
			isnull(RBI.MinValue ,0)	
		ELSE
			--Value more than breakpoint
			CASE WHEN isnull(BreakPointType,0) =1 
			THEN
				--Increasing at a ratio
				CASE WHEN isnull(RBI.MinValue ,0)	+ (((isnull(RAM.TotalValue,0) - isnull(BreakPointValue,0)) / isnull(AfterBreakPointPer,1)) * isnull(AfterBreakPointRate,0)) > isnull(RBI.MaxValue,0)
				THEN
					isnull(RBI.MaxValue,0)
				ELSE
					isnull(RBI.MinValue ,0)	+ (((isnull(RAM.TotalValue,0) - isnull(BreakPointValue,0)) / isnull(AfterBreakPointPer,1)) * isnull(AfterBreakPointRate,0))
				END
			ELSE
				--Specific set price 
				CASE WHEN isnull(RBI.SetValue ,0) > isnull(RBI.MaxValue,0)
				THEN
					isnull(RBI.MaxValue,0)
				ELSE
					isnull(RBI.SetValue ,0)
				END
			END
		END
	END as [Fee],
	RBI.StockID,
	STK.StockDescription ,
	RAM.AssessmentID
FROM Risk_Assessment_Master RAM
LEFT JOIN (SELECT * FROM Risk_Bill_Item ) RBI
	ON RAM.BillTemplateID = RBI.BillTemplateID
LEFT JOIN (SELECT StockID, StockDescription FROM AccStock) stk ON stk.StockID = RBI.StockID ) FEE
ON FEE.AssessmentID = RAM.AssessmentID 
--{where}
WHERE  (RAM.SurveyDate between DATEADD(YEAR, -3, GETDATE()) AND GETDATE())  
Group By EC.Surname, EC.Name, RAM.RiskAssessmentID,RAM.AssessmentTypeName,RBT.TemplateName,LS.Value,RAM.SurveyDate,E.Company,S.Surveyor,RAM.TotalValue,DM.DocNo,DD.Invoiced, 
	INS.Company, BR.Company, Req.Company, E.VendorNumber, RAN.[Date], RAN.Number, RAN.Prefix, EC.Title, EC.Initials, SC.[Consultant],ORD.contentssuminsured, Fee.StockDescription 
--{having}


GO