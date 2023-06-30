SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Acc_Auto_Bin_Packing]
(
	@StockControlID bigint
)

-----------------------------------------
--CREATED BY	: Freddy
--CREATED DATE	: 2023/06/08
-----------------------------------------

AS

--DECLARE @StockControlID bigint = 11167

DECLARE @StockID bigint = (Select Top 1 StockID From AccStockControl Where StockcontrolID = @StockControlID)
DECLARE @ContainerID int = (Select Top 1 ContainerID From AccStockControl where StockControlID = @StockControlID)

DECLARE @BinTable as TABLE
(
	QTY float,
	BinID int,
	ContainerID int,
	Bin varchar(max),
	BinRow varchar(max),
	BinNumber varchar(max),
	BinLevel varchar(max),
	BinRank int,
	MaxPallets int
)

Insert Into @BinTable
Select 
*
From (
Select 
	SUM(ISNULL(SB.QtyAllocated,0)) as [QTY],
	LL.LinkLookupID,
	LL.LinkedTo as [ContainerID],
	LL.Value as [Bin],
	BR.Value as [Bin Row],
	BN.Value as [Bin Number],
	BL.Value as [Bin Level],
	ISNULL(BA.BinRank,0) as [BinRank],
	ISNULL(BA.MaxPallets,99999999) as [MaxPallets]
From LinkLookup LL
Left Join AccStockControlBin SB
ON LL.LinkLookupID = SB.BinID
Left join AccStockControl SC
ON SB.StockControlID = SC.StockControlID
Left Join BinAdditional BA
ON LL.LinkLookupID = BA.LinkLookupID
Left Join Lookup BR
ON BA.BinRow = BR.LookupID
Left Join Lookup BN
ON BA.BinNumber = BN.LookupID
Left Join Lookup BL
ON BA.BinLevel = BL.LookupID
Where LL.Class = 'StockBin'
AND LL.LinkedTo = @ContainerID
Group By LL.LinkLookupID, LL.LinkedTo, LL.Value, BR.Value, BN.Value, BL.Value, BA.BinRank, ISNULL(BA.MaxPallets,99999999)) A
Where (A.QTY = 0 OR A.QTY < A.MaxPallets)
Order By BinRank



Select 
	 Top 1
		Bin
From @BinTable
Order By BinRank
GO