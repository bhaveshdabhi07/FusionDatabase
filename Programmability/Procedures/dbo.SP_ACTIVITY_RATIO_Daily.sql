SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_ACTIVITY_RATIO_Daily]
AS
------------------------------------------------------------------
--Created By : dylan (begrudgingly)
--Created Date : 2021-10-13
--Modified By : 
--Modified Date : 
------------------------------------------------------------------
INSERT INTO __ACTIVITYRATIO(RecordedDate,[Curries],[Location])
Select 
GETDATE(),
SUM(CAST(ISNULL(a.TodaysActivity,0) as float)) as [Curries],
LL.LinkedTo5
From AccMANUFACTURE_MATERIALS MM
LEFT JOIN V_TodaysActivityCalc a 
	on MM.LineID = a.LineID 
Left Join (Select * From Lookup where Class = 'STKAdditional5')  L
	ON MM.Additional3 = L.Value
Left Join LinkLookup LL
	ON MM.ToContainerID = LL.LinkLookupID
Group By LL.LinkedTo5
GO