SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Proc  [dbo].[sp_ScheduleDailyReportStaff] 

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
where (R.ReportPeriod='Daily'  and RS.TimeToSend < CONVERT(VARCHAR(5), getdate(),108) and isnull(IsInActive,0)=0)
and isnull(StaffID,0)<>0 and
(
 RS.ReportID Not in (Select ReportscheduleID from ReportSent_Schedule where convert(varchar,ReportDate,103)=convert(varchar ,Getdate(),103)and ScheduledID =RS.ReportScheduleSetID and ReportStaffID=ReportStaffID)
 

)
-- Daily contacts
GO