SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_WidgetLeaveDetails]
AS
select 
lv.StartDate,
lv.EndDate,
sf.Firstname,
sf.Surname,
lv.UserID as StaffID,
lvt.LeaveType as LeaveTypeName,
case 
when ((lv.isGranted is null or lv.isGranted = 0) and (lv.IsRejected is null or lv.IsRejected = 0)) 
then 'Pending' 
when (lv.isGranted = 1 and (lv.IsRejected is null or lv.IsRejected = 0)) 
then 'Approved' 
when ((lv.isGranted is null OR lv.isGranted = 0) and lv.IsRejected = 1) 
then 'Rejected' 
else  '' end as LeaveStatus,
sf.StaffPicture as StaffImage
from Leave lv
join Staff sf
on lv.UserID = sf.StaffID
left join LeaveType lvt
on lv.LeaveTypeID = lvt.LeaveTypeID
where sf.isActive='true'
GO