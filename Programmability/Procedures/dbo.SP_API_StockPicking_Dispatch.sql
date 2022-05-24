SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_StockPicking_Dispatch]
(
@UserID int,
@DisplaySummary bit = 1,
@FilterDocID bigint = 0,
@FilterClientID int =0 ,
@FilterClientAccountNumber varchar(4000) ='',
@FilterClientName varchar (4000) ='',
@FilterDocumentNumber bigint =0,
@FilterContainerID int = 0,
@FilterContainer varchar(1000) = ''
)

AS

--Created by : Hal Fynn
--Created date : 2018/10/30 08:01
--Last modified by : Freddy Schlechter
--Last modified : 2020/06/18 13:24

/*
DECLARE @UserID int = 1
DECLARE @DisplaySummary bit = 1
DECLARE @FilterDocID bigint = 0
DECLARE @FilterClientID int =0  
DECLARE @FilterClientAccountNumber varchar(4000) =''
DECLARE @FilterClientName varchar (4000) =''
DECLARE @FilterDocumentNumber bigint =0
DECLARE @FilterContainerID int = 0
DECLARE @FilterContainer varchar(1000) = ''
*/



SET ANSI_WARNINGS OFF
SET NOCOUNT ON


/*************************************************************************************
SUMMARY REPORT
**************************************************************************************/

IF @DisplaySummary = 1
BEGIN
--STEP 2-A: Create the Summary report
SELECT
CONVERT(BIGINT,DM.[DocID]) AS [DocID],
convert(varchar,DM.DocType) as [DocType],
CONVERT(INT,DM.DocNo) AS [DocNo],
ISNULL(ISNULL(PREV1.DocID,PREV3.DocID),0) as [SODocID],
ISNULL(ISNULL(Prev1.DocType,PREV3.DocType),'') as [SODocType],
ISNULL(ISNULL(Prev1.DocNo,Prev3.DocNo),0) as [SODOCNO],
ISNULL(ISNULL(PREV1.ClientPO,Prev3.ClientPO),'') as [SOREF],
convert(varchar,DM.DocStatus) AS [Status],
convert(varchar,DM.ClientPO) as [ClientOrder],
convert(varchar,DM.Descr) as [OrderDescription],
convert(varchar,DM.Memo) as [Notes],
convert(varchar,CASE WHEN ISNULL(DM.Delivery, 0) = 0 THEN 'Collection' ELSE 'Delivery'END) AS [CollectDeliver],
convert(varchar,E.accountnum) AS [ClientAcc],
convert(varchar,E.Company) AS [Client],
convert(varchar,REPLACE(ISNULL(DM.[Address],'') + ', ' + ISNULL(DM.City,'') + ', ' + ISNULL(DM.Region,'') + ', ' + ISNULL(DM.Country,'') + ', ' + ISNULL(DM.Code,''), ', , ', '')) AS [DeliveryAddress],
CONVERT(VARCHAR, DM.ETA, 120)  as [DeliveryDate],
convert(varchar,U.[SalesRep]),
stf.[StaffPicture] as [SalesRepPic],
Convert(Varchar, DM.DateCreated, 111) as  [DateCreated],
CONVERT(VARCHAR, ISNULL(DM.DueDate, DM.DateCompleted), 111) AS [DueDate],
convert(varchar,dbo.fnFormatNumber(sum(isnull(DD.Qty,0)))) AS [QtyOnDispatch],
convert(DECIMAL,Cast(Sum(DD.PriceEx * DD.Qty * ((100 - isnull(DD.Discperc,0))/100) * (1+ isnull(DD.HandlingFeePerc,0) /100 )) as money)) as [TotalExVAT],
convert(DECIMAL,cast(Sum(DD.PriceEx * DD.Qty * ((100 - isnull(DD.Discperc,0))/100)  * (1+ isnull(DD.HandlingFeePerc,0) /100 ) * (isnull(DD.Tax,0) /100 + 1) ) as money)) as [TotalInclVAT],
ISNULL(STK.RequiresBatchNo,0) as RequiresBatchNo,
ISNULL(STK.RequiresScanning,0) as RequiresScanning
FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT * FROM DEBTOR_DETAIL) DD
ON DM.DocID = DD.DocID
Left Join (Select DocID, DocType, DocNo, DocStatus, PreviousDocID, ClientPO From DEBTOR_MASTER Where DocType = 'Sales Order' ) PREV1
ON DM.PreviousDocID = PREV1.DocID
Left Join (Select DocID, DocType, DocNo, DocStatus, PreviousDocID, ClientPO From DEBTOR_MASTER Where DocType = 'Invoice' ) PREV2
ON DM.PreviousDocID = PREV2.DocID
Left Join (Select DocID, DocType, DocNo, DocStatus, PreviousDocID, ClientPO From DEBTOR_MASTER Where DocType = 'Sales Order' ) PREV3
ON PREV2.PreviousDocID = PREV3.DocID
LEFT JOIN (SELECT StockID,StockCode,StockDescription,SoldBy,StockType,SubTypeID,IsTangible,IsHidden,RequiresScanning,RequiresBatchNo FROM AccStock) STK
ON DD.StockID = STK.StockID
LEFT JOIN (SELECT accountnum,EntityID,Company FROM Entity) E
ON DM.EntityID = E.EntityID
LEFT JOIN (SELECT * FROM LinkLookup WHERE class LIKE 'StockContainer') LL
ON DD.ContainerID = LL.LinkLookupID
LEFT JOIN (SELECT * FROM Lookup) LU
ON STK.SoldBy = LU.LookupID
LEFT JOIN (SELECT * FROM Lookup WHERE Class LIKE 'StockType') ST
ON STK.StockType = ST.LookupID
LEFT JOIN (SELECT * FROM LinkLookup WHERE class LIKE 'StockSubType') SST
ON STK.SubTypeID = SST.LinkLookupID
LEFT JOIN ( SELECT StockID,ContainerID,SUM(Qty * Ratio) AS [Qty In Container]
FROM AccStockControl
GROUP BY StockID,ContainerID) SC
ON STK.StockID = SC.StockID
AND DD.ContainerID = SC.ContainerID
LEFT JOIN (SELECT LookupID,Value FROM Lookup) LD
ON ISNULL(DD.DivisionID, DD.DivisionID) = LD.LookupID
LEFT JOIN (SELECT UserID,ISNULL(Firstname, '') + ' ' + ISNULL(SurName, '') AS [SalesRep],StaffID FROM Users) U
ON DM.SalesRepID = U.UserID
LEFT JOIN Staff stf
ON U.StaffID = stf.StaffID
WHERE DM.DocType = 'Dispatch Note'
AND ISNULL(STK.IsTangible, 0) = 1
AND DM.DocStatus = 'Open'
AND isnull(DM.Archived,0) = 0
--{where}
/********FILTERING****************/
AND LL.LinkedTo in (SELECT DivisionID FROM UserDivisions where UserID = @UserID)
AND (isnull(@FilterDocID,0) = 0 OR DD.DocID = @FilterDocID)
AND (isnull(@FilterClientID,0) = 0 OR DM.EntityID = @FilterClientID)
AND (isnull(@FilterClientAccountNumber,'') = '' OR E.accountnum  like '%'+ @FilterClientAccountNumber + '%')
--AND (isnull(@FilterClientName,'') = '' OR E.Company  like '%' + @FilterClientName + '%')
AND (isnull(@FilterClientName,'') = '' OR E.Company  like '%' + @FilterClientName + '%' OR isnull(@FilterClientName,'') = '' OR DM.Other4  like '%' + @FilterClientName + '%' OR DM.ClientPO LIKE '%' + @FilterClientName +'%' OR DD.DocID LIKE '%' + @FilterClientName +'%')
AND (isnull(@FilterDocumentNumber,0) = 0 OR convert(varchar,DM.DocNo)  like '%' + Convert(varchar,@FilterDocumentNumber) + '%' OR Convert(varchar,PREV1.DocNo) LIKE '%' + Convert(varchar,@FilterDocumentNumber) + '%' OR DM.ClientPO LIKE '%' + Convert(varchar,@FilterDocumentNumber) +'%')
AND (isnull(@FilterContainerID,0) = 0 OR LL.LinkLookupID = @FilterContainerID)
AND (isnull(@FilterContainer,'') = '' OR LL.Value like  '%' + @FilterClientName + '%')
/********FILTERING****************/
GROUP BY
DM.DocID,
DM.DocType,
DM.DocNo,
DM.DocStatus,
DM.ClientPO,
DM.Descr,
DM.Memo,
ISNULL(DM.Delivery, 0),
E.accountnum,
E.Company,
DM.Address,
DM.City,
DM.Region,
DM.Country,
DM.Code,
DM.Eta,
U.SalesRep,
stf.StaffPicture,
DM.DateCreated ,
DM.DueDate,
DM.DateCompleted,
STK.RequiresBatchNo,
STK.RequiresScanning,
Prev1.DocID, Prev1.DocNo, Prev1.DocType, Prev1.ClientPO,
Prev3.DocID, Prev3.DocNo, Prev3.DocType, Prev3.ClientPO
ORDER BY  DM.DocNo desc
END


/*************************************************************************************
DETAILED REPORT
**************************************************************************************/

IF @DisplaySummary = 0
BEGIN
--STEP 2-B: Create the detailed report
SELECT
CONVERT(BIGINT,DD.LineID) AS [LineID],
CONVERT(BIGINT,DD.DocID) as [DocID],
CONVERT(VARCHAR,DM.[DocType]) AS [DocType],
CONVERT(int,DM.DocNo) AS [DocNo],
ISNULL(ISNULL(PREV1.DocID,PREV3.DocID),0) as [SODocID],
ISNULL(ISNULL(Prev1.DocType,PREV3.DocType),'') as [SODocType],
ISNULL(ISNULL(Prev1.DocNo,Prev3.DocNo),0) as [SODOCNO],
ISNULL(ISNULL(PREV1.ClientPO,Prev3.ClientPO),'') as [SOREF],
CONVERT(VARCHAR,DM.DocStatus)  AS [Status],
CONVERT(VARCHAR,DM.ClientPO) as [ClientOrder],
CONVERT(VARCHAR,CASE WHEN ISNULL(DM.Delivery, 0) = 0 THEN 'Collection' ELSE 'Delivery'END) AS [CollectDeliver],
CONVERT(VARCHAR,E.accountnum) AS [ClientAcc],
CONVERT(VARCHAR,E.Company) AS [Client],
REPLACE(ISNULL(DM.[Address],'') + ', ' + ISNULL(DM.City,'') + ', ' + ISNULL(DM.Region,'') + ', ' + ISNULL(DM.Country,'') + ', ' + ISNULL(DM.Code,''), ', , ', '') AS [DeliveryAddress],
CONVERT(VARCHAR, DM.ETA, 120)  as [DeliveryDate],
CONVERT(VARCHAR,U.[SalesRep]) AS [SalesRep],
stf.[StaffPicture] as [SalesRepPic],
Convert(Varchar, DM.DateCreated, 103) as  [DateCreated],
CONVERT(VARCHAR, ISNULL(DM.DueDate, DM.DateCompleted), 103) AS [DueDate],
CONVERT(BIGINT,DD.StockID) as [StockID],
CONVERT(VARCHAR,STK.StockCode) AS [Code],
CONVERT(VARCHAR,STK.StockDescription) AS [Description],
CONVERT(VARCHAR,DD.Comments) AS [Comments],
CONVERT(int,DD.ContainerID) as [ContainerID],
CONVERT(VARCHAR,LL.value) AS [Container],
CONVERT(VARCHAR,STK.DefaultBinName) as [BinName],
CONVERT(VARCHAR,SB.BatchNumber) AS [Batch],
CONVERT(VARCHAR,DD.Qty) AS [QtyOnDispatch],
convert(DECIMAL,Cast((DD.PriceEx * DD.Qty * ((100 - isnull(DD.Discperc,0))/100) * (1+ isnull(DD.HandlingFeePerc,0) /100 )) as money)) as [TotalExVAT],
convert(DECIMAL,cast((DD.PriceEx * DD.Qty * ((100 - isnull(DD.Discperc,0))/100)  * (1+ isnull(DD.HandlingFeePerc,0) /100 ) * (isnull(DD.Tax,0) /100 + 1) ) as money)) as [TotalInclVAT] ,
ISNULL(STK.RequiresScanning,0) as RequiresScanning,
ISNULL(STK.RequiresBatchNo,0) as RequiresBatchNo,
ISNULL(DD.SerialNumber,'') as [SerialNumber]
FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT * FROM DEBTOR_DETAIL) DD
ON DM.DocID = DD.DocID
Left Join (Select DocID, DocType, DocNo, DocStatus, PreviousDocID, ClientPO From DEBTOR_MASTER Where DocType = 'Sales Order' ) PREV1
ON DM.PreviousDocID = PREV1.DocID
Left Join (Select DocID, DocType, DocNo, DocStatus, PreviousDocID, ClientPO From DEBTOR_MASTER Where DocType = 'Invoice' ) PREV2
ON DM.PreviousDocID = PREV2.DocID
Left Join (Select DocID, DocType, DocNo, DocStatus, PreviousDocID, ClientPO From DEBTOR_MASTER Where DocType = 'Sales Order' ) PREV3
ON PREV2.PreviousDocID = PREV3.DocID
LEFT JOIN AccStockBatch SB
ON DD.StockBatchID = SB.StockBatchID
LEFT JOIN (SELECT StockID, CASE WHEN isnull(Barcode,'') ='' THEN StockCode ELSE Barcode END as [StockCode],StockDescription,SoldBy,StockType,SubTypeID,IsTangible,IsHidden,RequiresScanning,RequiresBatchNo, DefaultBinName  FROM AccStock) STK
ON DD.StockID = STK.StockID
LEFT JOIN (SELECT accountnum,EntityID,Company FROM Entity) E
ON DM.EntityID = E.EntityID
LEFT JOIN (SELECT * FROM LinkLookup WHERE class LIKE 'StockContainer') LL
ON DD.ContainerID = LL.LinkLookupID
LEFT JOIN (SELECT * FROM Lookup) LU
ON STK.SoldBy = LU.LookupID
LEFT JOIN (SELECT * FROM Lookup WHERE Class LIKE 'StockType') ST
ON STK.StockType = ST.LookupID
LEFT JOIN (SELECT * FROM LinkLookup WHERE class LIKE 'StockSubType') SST
ON STK.SubTypeID = SST.LinkLookupID
LEFT JOIN ( SELECT StockID,ContainerID,SUM(Qty * Ratio) AS [Qty In Container]
FROM AccStockControl
GROUP BY StockID,ContainerID) SC
ON STK.StockID = SC.StockID
AND DD.ContainerID = SC.ContainerID
LEFT JOIN (SELECT LookupID,Value FROM Lookup) LD
ON ISNULL(DD.DivisionID, DD.DivisionID) = LD.LookupID
LEFT JOIN (SELECT UserID,ISNULL(Firstname, '') + ' ' + ISNULL(SurName, '') AS [SalesRep],StaffID FROM Users) U
ON DM.SalesRepID = U.UserID
LEFT JOIN Staff stf
ON U.StaffID = stf.StaffID
WHERE DM.DocType = 'Dispatch Note'
AND ISNULL(STK.IsTangible, 0) = 1
AND DM.DocStatus = 'Open'
AND isnull(DM.Archived,0) = 0
--{where}
/********FILTERING****************/
AND LL.LinkedTo in (SELECT DivisionID FROM UserDivisions where UserID = @UserID)
AND (isnull(@FilterDocID,0) = 0 OR DD.DocID = @FilterDocID)
AND (isnull(@FilterClientID,0) = 0 OR DM.EntityID = @FilterClientID)
AND (isnull(@FilterClientAccountNumber,'') = '' OR E.accountnum  like '%'+ @FilterClientAccountNumber + '%')
--AND (isnull(@FilterClientName,'') = '' OR E.Company  like '%' + @FilterClientName + '%')
AND (isnull(@FilterClientName,'') = '' OR E.Company  like '%' + @FilterClientName + '%' OR isnull(@FilterClientName,'') = '' OR DM.Other4  like '%' + @FilterClientName + '%' OR DM.ClientPO LIKE '%' + @FilterClientName +'%' OR DD.DocID LIKE '%' + @FilterClientName +'%')
AND (isnull(@FilterDocumentNumber,0) = 0 OR convert(varchar,DM.DocNo)  like '%' + Convert(varchar,@FilterDocumentNumber) + '%' OR Convert(varchar,PREV1.DocNo) LIKE '%' + Convert(varchar,@FilterDocumentNumber) + '%' OR DM.ClientPO LIKE '%' + Convert(varchar,@FilterDocumentNumber) +'%')
AND (isnull(@FilterContainerID,0) = 0 OR LL.LinkLookupID = @FilterContainerID)
AND (isnull(@FilterContainer,'') = '' OR LL.Value like  '%' + @FilterClientName + '%')
/********FILTERING****************/
ORDER BY  DM.DocNo, DD.LineID desc
END

SET ANSI_WARNINGS ON
GO