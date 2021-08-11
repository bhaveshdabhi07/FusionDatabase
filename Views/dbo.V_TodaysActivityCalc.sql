SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[V_TodaysActivityCalc]
As
Select
MM.LineID,
IIF(CAST(ISNULL(L.info,0) as money)!=0,ROUND(MM.Additional8 * EXP((((-1)*DateDiff(day,MM.Additional11,GetDate())) * LOG(2))/CAST(ISNULL(L.info,0) as money)),2),0) as TodaysActivity
From AccMANUFACTURE_MATERIALS MM
Left Join (Select * From Lookup where Class = 'STKAdditional5')  L
ON MM.Additional3 = L.Value
GO