SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Get_POD_Line_Items]
(
	@DocID bigint
)
AS 

--Created By	:	Freddy Schlechter
--Created Date	:	2022-04-14


Select 
	DM.DocID,
	E.Company,
	DM.EntityID,
	DM.DateCompleted as DocDate,
	DM.DueDate as [DeliveryDate],
	DM.DocNo,
	DD.StockCode,
	DD.StockDescription,
	DD.Qty	
From DEBTOR_MASTER DM
Left Join DEBTOR_DETAIL DD
ON DM.DocID = DD.DocID
Left Join Entity E
ON DM.EntityID = E.EntityID
Where DM.DocID = @DocID
GO