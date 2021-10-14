SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_DU_Weight_Daily]
AS
------------------------------------------------------------------
--Created By : dylan (begrudgingly)
--Created Date : 2021-10-13
--Modified By : 
--Modified Date : 
------------------------------------------------------------------
INSERT INTO __DUWEIGHT(RecordedDate,DUWEIGHT,Location)
SELECT 
	GETDATE(),
    SUM(ISNULL(LL.LinkedTo4,0)),
	LL.LinkedTo5
From LinkLookup LL
Left Join Lookup L
    ON LL.LinkedTo5 = L.LookupID

Where LL.Class = 'StockContainer'
Group By LL.LinkedTo5
GO