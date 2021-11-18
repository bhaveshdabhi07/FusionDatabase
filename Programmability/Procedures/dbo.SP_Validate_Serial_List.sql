SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Validate_Serial_List]
(
	@DocID bigint,
	@LineID bigint
)
AS

-------------------------------
--Created By	:	Freddy	
--Created Date	:	2021/11/17
-------------------------------

--DECLARE @DocID bigint = 42293
--DECLARE @LineID bigint = 53349

Select
	DD.DocId,
	DD.LineID,
	DD.StockId,
	DD.StockCode,
	DD.StockDescription,
	DD.SerialNumber
From Debtor_Detail DD
Where DD.DocID = @DocID ANd DD.LineID = @LineID
GO