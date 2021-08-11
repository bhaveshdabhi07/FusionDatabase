SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Proc  [dbo].[sp_ScheduleWeeklyReportStaff] 

as 
-- Enter Daily staff
Insert into ReportSent_Schedule
(
StaffID
 ,ReportscheduleID
,ReportDate
,ReportStaffID
,ScheduledID
)


select 
StaffID
,RS.ReportID
,getdate()
,ReportStaffID
,ReportScheduleSetID
from Report_SchedulerSet RS 
Left join Report_Scheduler R on R.ReportscheduleID=RS.[ReportID]
Left Join ReportScheduleStaff S on RS.[ReportScheduleSetID]=S.ReportID
where (R.ReportPeriod='Weekly'  and RS.TimeToSend < CONVERT(VARCHAR(5), getdate(),108) and isnull(IsInActive,0)=0)
and isnull(RS.WeekDay,'') =DATENAME(dw,getdate()) and isnull(StaffID,0)<>0 and
(
 RS.ReportID Not in (Select ReportscheduleID from ReportSent_Schedule where convert(varchar,ReportDate,103)=convert(varchar ,Getdate(),103)and ScheduledID =RS.ReportScheduleSetID )
 and  S.ReportStaffID  Not in (Select ReportStaffID from ReportSent_Schedule where convert(varchar,ReportDate,103)=convert(varchar ,Getdate(),103) and ScheduledID =RS.ReportScheduleSetID )

)
-- Daily contacts
GO