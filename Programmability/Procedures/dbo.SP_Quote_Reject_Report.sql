SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Quote_Reject_Report]
(
	@FromDate datetime,
	@EndDate datetime,
	@StaffID varchar(500),
	@RejectReasonID varchar(500)
)

AS

/***********************************************/
--Created By	:	Freddy Schlechter
--Created Date	:	2024/06/24
--Modified by	:	
--Modified Date	:	
--Comment		:

/***********************************************/

--Test Params
--DECLARE @FromDate datetime = '2024-01-01 00:00:00'
--DECLARE @EndDate datetime = '2024-06-26 23:59:59'
--DECLARE @StaffID varchar(500) = '1,24,27,31,32'
--DECLARE @RejectReasonID varchar(500) = '46209,46210,46211'

;
WITH SalesConsultant as 
(
	Select
		Convert(int,value) as [SalesCons]
	From string_split(@StaffID,',')
)


,
RejectReason as
(
	Select
		Convert(int,value) as [RejectReasonID]
	From string_split(@RejectReasonID,',')
)

Select
	CM.DocID as [Doc No],
	DIV.Value as [Division],
	E.Company as [Client Name],
	U.CreatedBy as [Created By],
	CM.DateCreated as [Date Created],
	ISNULL(CM.Currency,'R') + ' ' + CD.[Total Excl] as [Total Excl],
	ISNULL(CM.Currency,'R') + ' ' + CD.Vat as [VAT],
	ISNULL(CM.Currency,'R') + ' ' + CD.[Total Incl] as [Total Incl],
	ISNULL(RR.Value,'') as [Reject Reason]

From COST_ESTIMATE_MASTER CM
Left Join 
			(
				Select
					DocID,
					dbo.fnFormatNumber(SUM(ISNULL(((PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100))),0))) as [Total Excl],
					dbo.fnFormatNumber(SUM(ISNULL(((PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100)  * (TAX /100.00 + 1)) - (PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100))),0))) as [Vat],
					dbo.fnFormatNumber(SUM(ISNULL(((PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100)  * (TAX /100.00 + 1))),0))) as [Total Incl]
				From COST_ESTIMATE_DETAIL 
				Group By DocID
			) CD
ON CM.DocID = CD.DocID
Left Join Entity E
ON CM.EntityId = E.EntityID
Left Join (Select StaffID, ISNULL(Firstname,'') + ISNULL(' ' + Surname,'') as [SalesConsultant] From Staff) S
ON CM.SalesRepID = S.StaffID
Left Join Lookup DIV
ON CM.DivisionID = DIV.LookupID
Left Join (Select UserID, ISNULL(Firstname,'') + ISNULL(' ' + Surname,'') as [CreatedBy] From Users) U
ON CM.CreatedBy = U.UserID
Left Join Lookup RR
ON CM.RejectReasonID = RR.LookupID
Where CM.DocStatus = 'Rejected'
AND CM.DateCreated BETWEEN @FromDate AND @EndDate
AND (ISNULL(@StaffID,'') = '' OR CM.SalesRepID IN (Select Convert(int,[SalesCons]) from SalesConsultant))
AND (ISNULL(@RejectReasonID,'') = '' OR CM.RejectReasonID IN (Select [RejectReasonID] from RejectReason))
GO