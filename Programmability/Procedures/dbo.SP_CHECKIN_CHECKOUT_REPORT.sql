SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_CHECKIN_CHECKOUT_REPORT]
(@UserName as varchar(5000),
@FromDate as datetime,
@ToDate	as datetime,
@DivisionID as nvarchar(max),
@JobDepartmentID as nvarchar(max),
@SiteID as nvarchar(max))
AS
select 
LR.UserID,
u.FirstName,
u.Surname,
CAST(LR.CreatedDate as date) as CreatedDate,
stf.Departmentid,
stf.JobDepartment,
LR.Type,
LR.CallOutReason,
LR.ClockIn,
LR.ClockOut,
LR.SiteID,
st.SiteName,
l.Value as BusinessUnit,
(select top 1 ISNULL(Address1,'')+' '+ISNULL(Address2,'')+' '+ISNULL(Address3,'')+' '+ISNULL(City,'')
+' '+ISNULL(Region,'')+' ' +ISNULL(Code,'')+' '+ISNULL(Country,'')+' '+ISNULL(Address4,'')
from EntityAddress 
where EntityID=e.EntityID
order by Case when IsDefault=1 then 1   
when AddressType='Physical' then 2 
else 3 end) as SiteAddress,
STUFF((SELECT ', ' + ld.Value
         FROM UserDivisions ud
		 join Lookup ld on ud.DivisionID = ld.LookupID
         WHERE ud.UserID = LR.UserID
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as DivisionName,
LR.Comment,
LBT.Value as BreakType,
LCT.Value as ClockInTypeName
from User_clockIn LR
join Users u on LR.UserID = u.UserID
join Staff stf on u.StaffID = stf.StaffID
left join SiteDetails st on LR.SiteID = st.SiteID
left join Entity e on st.EntityID = e.EntityID
left join Lookup l on stf.JobDepartment = l.LookupID
left join Lookup LBT on LBT.LookupID = LR.BreakType
left join Lookup LCT on LCT.LookupID = LR.ClockInTypeID
where (@UserName IS NULL OR u.FirstName LIKE '%'+@UserName+'%' OR u.Surname LIKE '%'+@UserName+'%')
AND (@FromDate IS NULL OR CAST(LR.CreatedDate as date) >= CAST(@FromDate as date))
AND (@ToDate IS NULL OR CAST(LR.CreatedDate as date) <= CAST(@ToDate as date))
AND (@DivisionID IS NULL OR LR.UserID IN (select UserID from UserDivisions where CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @DivisionID + ',') > 0))
AND (@JobDepartmentID IS NULL OR CharIndex(',' + convert(varchar,stf.JobDepartment) +',' ,  ',' + @JobDepartmentID + ',') > 0)
AND (@SiteID IS NULL OR CharIndex(',' + convert(varchar,LR.SiteID) +',' ,  ',' + @SiteID + ',') > 0)
GO