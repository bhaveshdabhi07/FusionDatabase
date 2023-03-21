SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_GET_UDF_CONFIG_EXPORT]
@FormName VARCHAR(500),
@FormID INT,
@EnableWebForms bit = 0,
@RoleID INT = null,
@TempID INT = null,
@StatusID INT = null
as
--Created by :
--Created date :
--Modified by : Dylan
--Last modified : 2023/02/01
--Comments : removed the worst SQL i have ever seen, group logic.

DECLARE @CustomFormID int = (select Top 1 formID from CustomFieldForms where formName = @FormName)

Declare @ConfigData Table
(
UDFPermissionID int,
FormID int,
GroupID int,
SubGroupID int,
CustomFieldID int,
IsRequired bit,
Position int,
IsHidden bit,
FieldPosition int,
UserLevel varchar(1000),
Status varchar(1000)
)

insert into @ConfigData
select up.UDFPermissionID,up.FormID,GroupID,SubGroupID,CustomFieldID,upf.IsRequired,up.Position,up.IsHidden,FieldPosition
,ul.Userlevel,l.Value from UDFPermission up left join
UDFPermissionFields upf on up.UDFPermissionID = upf.UDFPermissionID
join UserLevel ul on up.RoleID = ul.UserLevelID
left join Lookup l on up.StatusID = l.LookupID
where (@RoleID IS NULL OR RoleID=@RoleID) and up.ModuleID = @FormID AND up.FormID = @CustomFormID AND (@StatusID IS NULL OR up.StatusID = @StatusID)

select
l.LookupID as GroupID,
l.Value as GroupName,
ll.LinkLookupID as SubGroupID,
ll.Value as SubGroupName,
cf.CustomFieldID,
cf.Fieldname,
cf.FieldType,
cf.ControlType,
cf.FieldDescription,
cf.ListItems,
cf.qfType,
ff.formID,
ff.formName,
cf.DoNotPrint,
ISNULL(cf.SignatureRequired,0) as [SignatureRequired],
ISNULL(cf.ImageRequired,0) as [ImageRequired],
ll.IsActive as IsMinimized,
cd.Position,
cd.IsHidden,
cd.IsRequired as isRequired,
cd.FieldPosition,
cd.UserLevel,
cd.Status
from Lookup l
join LinkLookup ll
on l.LookupID = ll.LinkedTo
and ll.Class = 'udfsubgroup'
join CustomFields cf
on cf.GroupID = l.LookupID
and cf.SubGroupID = ll.LinkLookupID
join CustomFieldForms ff
on ff.formID = cf.FormName
left join @ConfigData cd
on cd.FormID = ff.formID AND cd.GroupID = cf.GroupID AND cd.SubGroupID = cf.SubGroupID AND cd.CustomFieldID = cf.CustomFieldID
where
l.Class = 'udgroups'
and ff.formName = @FormName
AND ((@FormID = 13 AND cf.TempID = @TempID) OR ISNULL(@FormID,0) <> 13)
AND ((@EnableWebForms = 1 AND ISNULL(l.OrAlternative,0) = 1)
OR (@EnableWebForms = 0 AND ISNULL(l.OrAlternative,0) = 0))
order by l.Value,ll.Value,cf.Fieldname

delete from @ConfigData
GO