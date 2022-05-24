SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_WhereIsMySerialCheck]
(
@SerialNumber varchar(max),
@StockID bigint
)
AS

--------------------------------
--Created By	:	Freddy
--Created Date	:	24/05/2022
--------------------------------

--DECLARE @SerialNumber varchar(max) = '369852'
--DECLARE @StockID bigint = 1241

DECLARE @ContainerCheck as TABLE
(
	StockID bigint,
	ContainerID int,
	Container varchar(max),
	[TotalAvailable] decimal(18,2),
	LastDate datetime
)

Insert Into @ContainerCheck (StockID, ContainerID, Container, TotalAvailable, LastDate)
Select 
	A.StockID,
	A.ContainerID,
	A.Container,
	Convert(decimal(18,2),A.[Total Available]),
	A.LastDate
From 
	(Select 
		SC.StockID,
		MAX(LL.LinkLookupID) as [ContainerID],
		MAX(LL.Value) as [Container],
		MAX(SC.AdjustDate) as [LastDate],
		SUM(SC.QTY) as [Total Available]
	From AccStockControl SC
	Left Join LinkLookup LL
	ON SC.ContainerID = LL.LinkLookupID
	Where SC.StockID = @StockID
	AND (@SerialNumber IS NULL OR SC.SerialNumber = @SerialNumber)
	Group By SC.StockID) A

Select * From @ContainerCheck
GO