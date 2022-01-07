SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Staff_Calendar]
(
@StartDate datetime,
@EndDate datetime,
@StaffIDs nvarchar(max)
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
left join Staff st on sca.StaffID=st.StaffID
left join Users usr on st.StaffID=usr.StaffID
where sca.StaffCalendarID=sca1.StaffCalendarID
ORDER BY isnull(usr.FirstName,'')+' '+isnull(usr.Surname,'')
FOR XML PATH('')),1,1,'')) AS CSV
from StaffCalendarAssignee sca1

SELECT
SC.StaffCalendarID AS id, 
'<b>Calendar Type:</b> '+isnull(SCT.Value,'')+'<br/>  <b>Assignees:</b>'+Assignees as title, 
sc.StartDate as StartDate,
sc.EndDate as EnDate,
(USR.FirstName +' '+USR.Surname) as StaffName,
STF.StaffPicture as StafPicture,
SCT.Colour as backgroundColor,
'#fffff' as textColor,
SCST.Value AS [Status], 
SC.Description Notes,
'' Subject
 FROM StaffCalendar AS SC
 LEFT JOIN Lookup SCT ON SC.StaffCalendarTypeID =SCT.LookupID
 LEFT JOIN Staff STF ON SC.StaffID = STF.StaffID
 LEFT JOIN Users USR ON STF.StaffID = USR.UserID
 LEFT JOIN Lookup SCST ON SC.StaffCalendarStatusID =SCST.LookupID
 LEFT JOIN @StaffCalendarAssgineed SCA ON SC.StaffCalendarID=SCA.StaffCalendarID
 WHERE  ((isnull(@StaffIDs,'') ='') or (CharIndex(',' + convert(nvarchar(max),SC.StaffID) +',' ,  ',' + @StaffIDs + ',') > 0))
 AND CAST(SC.StartDate as date) >= CAST(@StartDate as date) 
 AND CAST(SC.EndDate as date) <= CAST(@EndDate as date)

END
GO