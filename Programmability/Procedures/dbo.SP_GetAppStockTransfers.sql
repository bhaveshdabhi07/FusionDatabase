SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetAppStockTransfers]
(
@Search varchar(max) = NULL,
@UserID int = NULL,
@FromContainer varchar(max) = NULL,
@ToContainer varchar(max) = NULL,
@Status varchar(max) = NULL,
@DocID bigint = NULL,
@DocNo bigint = NULL
)
AS

------------------------------------------
--Created By : Freddy Schlechter
--Created Date : 2021/11/09

------------------------------------------

--DECLARE @Search varchar(max) = ''
--DECLARE @UserID int = NULL
--DECLARE @FromContainer varchar(max) = ''
--DECLARE @ToContainer varchar(max) = NULL
--DECLARE @Status varchar(max) = ''
--DECLARE @DocID bigint = 0
--DECLARE @DocNo bigint = 0

Select
EM.DocID,
EM.DocNo,
ISNULL(U.FirstName,'') + ' ' + ISNULL(U.Surname,'') as [CreatedBy],
EM.CreatedBy as [CreatedByID],
EM.DateCreated,
EM.DateCompleted,
EM.DocType,
EM.DocStatus,
EM.ClientPO,
EM.Memo,
EM.ClientID,
E.Company,
EM.StockID,
AST.StockCode,
AST.StockDescription,
Convert(float,EM.Qty) as [QTY],
EM.FromContainerID,
FrmC.Value as [FromContainer],
EM.ToContainerID,
ToC.Value as [ToContainer],
EM.DivisionID,
Div.Value as [Division]

From EXPENDITURE_MASTER EM
Left Join LinkLookup FrmC
ON EM.FromContainerID = FrmC.LinkLookupID
Left Join LinkLookup ToC
ON EM.ToContainerID = ToC.LinkLookupID
Left Join Lookup Div
ON EM.DivisionID = Div.LookupID
Left Join Entity E
ON EM.ClientID = E.EntityID
Left Join Users U
ON EM.CreatedBy = U.UserID
Left Join AccStock AST
ON EM.StockID = AST.StockID
Where EM.DocType = 'Stock Transfer'
AND (ISNULL(@Search,'') = '' OR @Search LIKE '%' + E.Company + '%' OR @Search LIKE '%' + EM.Memo + '%' OR @Search LIKE '%' + AST.StockCode + '%' OR @Search LIKE '%' + AST.StockDescription + '%')
AND (ISNULL(@UserID,0) = 0 OR @UserID = EM.CreatedBy)
AND (ISNULL(@FromContainer,'') = '' OR @FromContainer LIKE '%' + FrmC.Value + '%')
AND (ISNULL(@ToContainer,'') = '' OR @ToContainer LIKE '%' + ToC.Value + '%')
AND (ISNULL(@Status,'') = '' OR @Status = EM.DocStatus)
AND (ISNULL(@DocID,0) = 0 OR @DocID = EM.DocID)
AND (ISNULL(@DocNo,0) = 0 OR @DocNo = EM.DocNo)
AND EM.DocStatus <> 'Completed'
GO