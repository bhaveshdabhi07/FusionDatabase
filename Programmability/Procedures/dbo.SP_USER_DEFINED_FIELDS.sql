SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_USER_DEFINED_FIELDS]
@EntityID nvarchar(max),
@FormName VARCHAR(500),
@FormID INT,
@IsCustomize bit = 0,
@GroupID INT = null,
@SubGroupID INT = null,
@EnableWebForms bit = 0,
@UserID INT = null,
@TempID INT = null,
@IsSearch bit = 0
as
--Created by :
--Created date :
--Modified by : Bhavesh Dabhi
--Last modified : 2024/06/25
--Comments : Added new filter for searching the UDF

Declare @GroupIDs Table
(
  GroupID int,
  UserID int
)

--DYLAN, this code is incredily slow and does literally nothing.
--come fight me if you want it back

--Insert into @GroupIDs
--select
--ud.GroupID,
--ud.UserID
--from UDFUserGroupMapping ud
--join CustomFields cf
--on cf.GroupID = ud.GroupID
--join CustomFieldForms ff
--on ff.formID = cf.FormName
--where ud.UserID != @UserID
--AND ff.formName = @FormName
--AND ((@FormID = 13 AND cf.TempID = @TempID) OR ISNULL(@FormID,0) <> 13)

--delete from @GroupIDs
--where GroupID IN (select GroupID from UDFUserGroupMapping where UserID = @UserID)

;
WITH CustomFieldTable AS
(
	select
	CustomFieldValueID,
	cffv.EntityID,
	cffv.Value,
	cffv.CustomFieldID,
	cffv.ImagePath,
	cffv.[Signature],
	cffv.tempID
	from CustomFieldValues cffv
	where ((@IsSearch = 0 AND EntityID = @EntityID) OR (@IsSearch = 1)) --does not use charindex anymore. VERY IMPORTANT, DO NOT CHANGE BACK, it will cost 10000% performance loss
	AND (CapturedType = @FormID or @FormID is null)
	AND ((@IsSearch = 0 AND @EntityID IS NOT NULL) OR (@IsSearch = 1))
)

select
	ss.*,
	cfv.EntityID,
	ISNULL(cfv.Value,'') as FieldValue,
	ISNULL(cfv.ImagePath,'') as ImagePath,
	ISNULL(cfv.[Signature],'') as [Signature],
	cfv.CustomFieldValueID,
	cfv.tempID
from
(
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
	cf.DoNotPrint,
	ISNULL(cf.SignatureRequired,0) as [SignatureRequired],
	ISNULL(cf.ImageRequired,0) as [ImageRequired],
	ll.IsActive as IsMinimized,
	cf.[Order]
	from Lookup l
	join LinkLookup ll
	on l.LookupID = ll.LinkedTo
	and ll.Class = 'udfsubgroup'
	join CustomFields cf
	on cf.GroupID = l.LookupID
	and cf.SubGroupID = ll.LinkLookupID
	join CustomFieldForms ff
	on ff.formID = cf.FormName
	where
	l.Class = 'udgroups'
	and ff.formName = @FormName
	AND ((@FormID = 13 AND cf.TempID = @TempID) OR ISNULL(@FormID,0) <> 13)
	AND ((@EnableWebForms = 1 AND ISNULL(l.OrAlternative,0) = 1)
	OR (@EnableWebForms = 0 AND ISNULL(l.OrAlternative,0) = 0))
)ss
Left join CustomFieldTable cfv
	on ss.CustomFieldID = cfv.CustomFieldID
where
(
(@EnableWebForms = 1 AND @IsCustomize = 0 AND cfv.CustomFieldValueID IS NOT NULL)
OR (@EnableWebForms = 1 AND @IsCustomize = 1)
OR (@EnableWebForms = 0 AND @IsCustomize = 1)
OR (@EnableWebForms = 0 AND @IsCustomize = 0)
)
AND (@GroupID IS NULL OR ss.GroupID = @GroupID)
AND (@SubGroupID IS NULL OR ss.SubGroupID = @SubGroupID)
AND ((select COUNT(*) from @GroupIDs) = 0 OR ss.GroupID NOT IN (select GroupID from @GroupIDs))
GO