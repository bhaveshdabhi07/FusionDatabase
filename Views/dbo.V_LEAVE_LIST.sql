SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE     View [dbo].[V_LEAVE_LIST]
as
select 
lv.LeaveID,
lv.UserID,
lv.LeaveTypeID,
lv.PeriodTypeID,
lv.DivID,
sf.JobDepartment,
lv.DateCreated,
lv.StartDate,
lv.EndDate,
ISNULL(lv.NoDaysTaken,0) as NoDaysTaken,
Cast(IIF(ISNULL(lv.NoDaysTaken,0)=0,0,lv.NoDaysTaken*8) as Decimal(18,2)) LeaveHours,
lv.LeaveCycle,
lv.Comments,
lv.isGranted,
lv.JobPositionID,
lv.TimeSheet,
lv.LeaveProfileID,
lv.Appr1,
lv.Appr2,
lv.Appr3,
lv.isAppr1,
lv.isAppr2,
lv.isAppr3,
lv.StudyNoteFileName,
lv.IsRejected,
lv.DateApproved,
lv.ApproveComments,
ISNULL(lv.NoDaysTaken,0) as ActualLeaveDays,
sf.Firstname,
sf.Surname,
(sf.Firstname +' ' + sf.Surname) as UserName,
sf.Email as StaffEmail,
lvt.LeaveType as LeaveTypeName,
isnull(lvt.Color,'#000000') as LeaveTypeColor,
lvper.LeavePeriod as PeriodTypeName,
lpd.LeaveName as LeaveProfileName,
sf.StaffNum as EmpNo,
div.Value as DivisionName,
bu.Value as BusinessUnitName,
po.Value as PositionName,
ctry.Value as CountryName,
case 
when ((lv.isGranted is null or lv.isGranted = 0) and (lv.IsRejected is null or lv.IsRejected = 0)) 
then 'Pending' 
when (lv.isGranted = 1 and (lv.IsRejected is null or lv.IsRejected = 0)) 
then 'Approved' 
when ((lv.isGranted is null OR lv.isGranted = 0) and lv.IsRejected = 1) 
then 'Rejected' 
else  '' end as LeaveStatus,
sf.StaffPicture as StaffImage,
Isnull(STUFF((case when ((lv.Appr1 = 0 or lv.Appr1 is null) and (Isnull(Ap2.Firstname+' ','') + Isnull(Ap2.Surname, '') = '')) then '' else ','+Isnull(Ap2.Firstname+' ','')+Isnull(Ap2.Surname,'') end )+
(case when ((lv.Appr2 = 0 or lv.Appr2 is null) and (Isnull(Ap1.Firstname+' ','') + Isnull(Ap1.Surname, '') = '')) then '' else ','+Isnull(Ap1.Firstname+' ','')+Isnull(Ap1.Surname,'') end)+
(case when ((lv.Appr2 = 0 or lv.Appr2 is null) and (Isnull(Ap3.Firstname+' ','') + Isnull(Ap3.Surname, '') = '')) then '' else  ','+Isnull(Ap3.Firstname+' ','')+Isnull(Ap3.Surname,'') end),1,1,''),'') as PendingApprovers,
Isnull(STUFF((case when Isnull(Ap2.Firstname+' ','') + Isnull(Ap2.Surname, '') = '' then '' else ','+Isnull(Ap2.Firstname+' ','')+Isnull(Ap2.Surname,'') end )+
(case when Isnull(Ap1.Firstname+' ','') + Isnull(Ap1.Surname, '') = '' then '' else ','+Isnull(Ap1.Firstname+' ','')+Isnull(Ap1.Surname,'') end)+
(case when Isnull(Ap3.Firstname+' ','') + Isnull(Ap3.Surname, '') = '' then '' else  ','+Isnull(Ap3.Firstname+' ','')+Isnull(Ap3.Surname,'') end),1,1,''),'') as Approvers,
Ap1.StaffPicture StaffPictureAppr1,Ap2.StaffPicture StaffPictureAppr2,Ap3.StaffPicture StaffPictureAppr3,Isnull(Ap1.Firstname+' ','')+Isnull(Ap1.Surname,'') as Appr1Name,
Isnull(Ap2.Firstname+' ','')+Isnull(Ap2.Surname,'') as Appr2Name,Isnull(Ap3.Firstname+' ','')+Isnull(Ap3.Surname,'') as Appr3Name,
ISNULL(Ap1.BusinessEmail,Ap1.Email) as Appr1Email,
ISNULL(Ap2.BusinessEmail,Ap2.Email) as Appr2Email,
ISNULL(Ap3.BusinessEmail,Ap3.Email) as Appr3Email,
sf.BusinessEmail,
lv.HoursPerDay
from Leave lv
join Staff sf
on lv.UserID = sf.StaffID
left join Lookup div
on sf.Departmentid = div.LookupID
left join Lookup bu
on sf.JobDepartment = bu.LookupID
left join Lookup po
on sf.position = po.LookupID
left join LeaveProfileDetails lpd
on sf.LeaveProfileID = lpd.LeavedefaultID
left join Lookup ctry
on lpd.CountryID = ctry.LookupID
left join LeaveType lvt
on lv.LeaveTypeID = lvt.LeaveTypeID
left join LeavePeriod lvper
on lv.PeriodTypeID = lvper.LeavePeriodID
left join Staff Ap1
on lv.Appr1 = ap1.StaffID
left join Staff Ap2
on lv.Appr2 = ap2.StaffID
left join Staff Ap3
on lv.Appr3 = ap3.StaffID
where sf.isActive='true'
GO