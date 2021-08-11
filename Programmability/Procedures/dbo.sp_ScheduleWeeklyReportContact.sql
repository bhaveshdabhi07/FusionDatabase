SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Proc  [dbo].[sp_ScheduleWeeklyReportContact] 

as 
-- Enter Daily staff
Insert into ReportSent_Schedule
(
EID
 ,ReportscheduleID
,ReportDate
,ReportEEID
,ScheduledID
)

select 
S.EntityID
,RS.ReportID
,getdate()
,ReportEEID
,ReportScheduleSetID
from Report_SchedulerSet RS 
Left join Report_Scheduler R on R.ReportscheduleID=RS.[ReportID]
Left Join ReportScheduleEntity S on RS.[ReportScheduleSetID]=S.ReportID
where (R.ReportPeriod='Weekly'  and RS.TimeToSend < CONVERT(VARCHAR(5), getdate(),108) and isnull(IsInActive,0)=0)
and isnull(S.EntityID,0)<>0 and isnull(RS.WeekDay,'') =DATENAME(dw,getdate()) and
(
 RS.ReportID Not in (Select ReportscheduleID from ReportSent_Schedule where convert(varchar,ReportDate,103)=convert(varchar ,Getdate(),103) and ScheduledID =RS.ReportScheduleSetID and ReportEEID=ReportEEID)
)
GO