SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Staff_Calendar]
(
@StartDate datetime,
@EndDate datetime,
@StaffIDs nvarchar(max),
@Types nvarchar(max),
@Status nvarchar(max),
@ShiftTypes nvarchar(max),
@CompanyName nvarchar(max),
@JobName nvarchar(max)
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2022/02/05
Last modified by  :     
Last modified     :     
Note			  :	   

***************************************************************************/
BEGIN
Declare @StaffCalendarAssgineed table
(
	StaffCalendarID int,
	Assignees nvarchar(max)
)

Insert into @StaffCalendarAssgineed
select 
 distinct sca1.StaffCalendarID,(SELECT STUFF(
(SELECT ',' + isnull(usr.FirstName,'')+' '+isnull(usr.Surname,'')
FROM StaffCalendarAssignee sca
left join Users usr on sca.StaffID=usr.UserID
where sca.StaffCalendarID=sca1.StaffCalendarID
ORDER BY isnull(usr.FirstName,'')+' '+isnull(usr.Surname,'')
FOR XML PATH('')),1,1,'')) AS CSV
from StaffCalendarAssignee sca1

SELECT
SC.StaffCalendarID AS id, 
'<b>'+(STF.FirstName +' '+STF.Surname)+'</b><br/><b>'+(CONVERT(VARCHAR(10), CAST(SBD.StartTime AS TIME), 0) + ' - ' +CONVERT(VARCHAR(10), CAST(SBD.EndTime AS TIME), 0))+'</b>' as title, 
SBD.Date as StartDate,
SBD.Date as EnDate,
(STF.FirstName +' '+STF.Surname) as StaffName,
STF.StaffPicture as StaffPicture,
SCT.Value as CalenderType,
ISNULL(SCT.Colour,'#000000') as backgroundColor,
'#fffff' as textColor,
SCST.Value AS [Status], 
SC.Description,
'' Subject,
ISNULL(SCST.Colour,'#000000') as StatusColor,
ST.Value as ShiftType,
e.Company,
ec.FirstName + ' ' + ec.Surname as Contact,
p.JobCode + (CASE WHEN p.ProjectName IS NULL THEN '' ELSE ' - ' + p.ProjectName END) as JobName,
[AssigneeWithImages] = JSON_VALUE(
								REPLACE(
									(Select _ = CAST(u.Firstname +' '+ u.Surname +'~'+ ISNULL(s.StaffPicture,'') AS VARCHAR(max)) From StaffCalendarAssignee SCA 
									Left Join Users u ON SCA.StaffID = u.UserID
									Left Join Staff s ON u.StaffID = s.StaffID
									Where SCA.StaffCalendarID = SC.StaffCalendarID FOR JSON PATH)
									,'"},{"_":"',', '),'$[0]._')
 FROM StaffCalendar AS SC
 LEFT JOIN StaffBookingDate SBD ON SC.StaffCalendarID = SBD.StaffCalendarID
 LEFT JOIN Lookup SCT ON SC.StaffCalendarTypeID =SCT.LookupID
 LEFT JOIN Staff STF ON SBD.StaffID = STF.StaffID
 LEFT JOIN Users USR ON STF.StaffID = USR.UserID
 LEFT JOIN Lookup SCST ON SC.StaffCalendarStatusID =SCST.LookupID
 LEFT JOIN Lookup ST ON SC.ShiftTypeID =ST.LookupID
 LEFT JOIN Entity e on SC.EntityID = e.EntityID
 LEFT JOIN EntityContact ec on SC.EntityContactID = ec.EntityContactID
 LEFT JoiN Projects p on SC.JobID = p.ProjectID
 LEFT JOIN @StaffCalendarAssgineed SCA ON SC.StaffCalendarID=SCA.StaffCalendarID
 WHERE ((isnull(@StaffIDs,'') ='') or (CharIndex(',' + convert(nvarchar(max),SBD.StaffID) +',' ,  ',' + @StaffIDs + ',') > 0))
 AND ((isnull(@Types,'') ='') or (CharIndex(',' + convert(nvarchar(max),SC.StaffCalendarTypeID) +',' ,  ',' + @Types + ',') > 0))
 AND ((isnull(@Status,'') ='') or (CharIndex(',' + convert(nvarchar(max),SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0))
 AND ((isnull(@ShiftTypes,'') ='') or (CharIndex(',' + convert(nvarchar(max),SC.ShiftTypeID) +',' ,  ',' + @ShiftTypes + ',') > 0))
 AND ((isnull(@CompanyName,'') ='') or (e.Company LIKE '%'+@CompanyName+'%'))
 AND ((isnull(@JobName,'') ='') or (p.JobCode LIKE '%'+@JobName+'%' OR p.ProjectName LIKE '%'+@JobName+'%'))
 AND CAST(SBD.Date as date) >= CAST(@StartDate as date) 
 AND CAST(SBD.Date as date) <= CAST(@EndDate as date)

END
GO