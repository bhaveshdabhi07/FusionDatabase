SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_USER_DEFINED_FIELDS_COLUMN]
@FormName VARCHAR(500),
@FormID INT,
@EnableWebForms bit = 0,
@UserID INT = null
as

--Created by : 
--Created date : 
--Modified by : BHAVESH DABHI
--Last modified : 2019/11/14	
--Comments    : Optimized the sp

Declare @GroupIDs Table
(
  GroupID int,
  UserID int
)

Insert into @GroupIDs
select ud.GroupID,ud.UserID from UDFUserGroupMapping ud
join CustomFields cf on cf.GroupID = ud.GroupID
join CustomFieldForms ff on ff.formID = cf.FormName
where ud.UserID != @UserID
AND  ff.formName = @FormName

delete from @GroupIDs
where GroupID IN (select GroupID from UDFUserGroupMapping where UserID = @UserID)

select ss.*
 from 
(select 
l.LookupID as GroupID,
l.Value as GroupName, 
ll.LinkLookupID as SubGroupID,
ll.Value as SubGroupName,
cf.CustomFieldID,
cf.Fieldname
from Lookup l 
join LinkLookup ll on l.LookupID = ll.LinkedTo
join CustomFields cf on cf.GroupID = l.LookupID and cf.SubGroupID = ll.LinkLookupID
join CustomFieldForms ff on ff.formID = cf.FormName
 where
 l.Class = 'udgroups' 
 and ll.Class = 'udfsubgroup' 
 and ff.formName = @FormName
 AND ((@EnableWebForms = 1 AND ISNULL(l.OrAlternative,0) = 1)
 OR (@EnableWebForms = 0 AND ISNULL(l.OrAlternative,0) = 0))
 )ss 
 where 
 ((select COUNT(*) from @GroupIDs) = 0 OR ss.GroupID NOT IN (select GroupID from @GroupIDs))
GO