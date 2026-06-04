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
@DivisionUserLevelID INT = null,
@IsDetailsTab bit = 0,
@IsPreview BIT = 0
as
--Created by :
--Created date :

--Modified by : Hemendra Vanpariya
--Last modified : 2026/01/13
--Comments : Added IsPreview  condition to get both detail and UDF tab token data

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
	cffv.tempID,
	cffv.UserSignaturePath,
	cffv.CreatedBy,
	cffv.CreatedDate,
	cffv.ModifiedBy,
	cffv.ModifiedDate,
	cffv.IsVerified,
	cffv.VerifiedDate,
	cffv.VerifiedBy
	from CustomFieldValues cffv
	where EntityID = @EntityID --does not use charindex anymore. VERY IMPORTANT, DO NOT CHANGE BACK, it will cost 10000% performance loss
	AND (CapturedType = @FormID or @FormID is null)
	AND @EntityID IS NOT NULL
)

select
	ss.*,
	cfv.EntityID,
	ISNULL(cfv.Value,'') as FieldValue,
	ISNULL(cfv.ImagePath,'') as ImagePath,
	ISNULL(cfv.[Signature],'') as [Signature],
	cfv.CustomFieldValueID,
	cfv.tempID,
	ISNULL(cfv.UserSignaturePath,'') as UserSignaturePath,
	ed.PublicID as ImageDocPublicID,
	ed.EntityDocumentID as ImageDocID,
	cd.FirstName+' '+cd.Surname as CreatedByName,
	cfv.CreatedDate,
	md.FirstName+' '+md.Surname as ModifiedByName,
	cfv.ModifiedDate,
	isnull(cfv.IsVerified,0) as IsVerified,
	vd.FirstName+' '+vd.Surname as VerifiedByName,
	cfv.VerifiedDate
from
(
	select
	l.LookupID as GroupID,
	l.IsVerificationRequired,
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
	cf.[Order],
	ISNULL(cf.IsUserSignature,0) as [IsUserSignature],
	cf.DefaultVal,
	ISNULL(cf.IsRequireScan,0) as [IsRequireScan],
	l.IsAllDiv as AlwaysDisplay,
	ISNULL(cf.ShowDefaultImage,0) as [ShowDefaultImage],
	dfed.PublicID [DefaultImagePublicID],
	cf.IsDisplayInDetails,
	ISNULL(cfg.IsEditable,0) as AlwaysEditable
	from Lookup l
	join LinkLookup ll
	on l.LookupID = ll.LinkedTo
	and ll.Class = 'udfsubgroup'
	join CustomFields cf
	on cf.GroupID = l.LookupID
	and cf.SubGroupID = ll.LinkLookupID
	join CustomFieldForms ff
	on ff.formID = cf.FormName
	left join CustomFieldGroups cfg
	on cf.GroupID = cfg.GroupID
	Left join (Select MAX(PublicID) as PublicID, CustomFieldID From EntityDocument Group By CustomFieldID) dfed
	on cf.CustomFieldID = dfed.CustomFieldID
	where
	l.Class = 'udgroups' 
	AND cf.InActive=0
	and ff.formName = @FormName
	AND (@DivisionUserLevelID IS NULL OR cf.UserLevelID = @DivisionUserLevelID OR cf.UserLevelID IS NULL)
	AND (@IsPreview = 1 OR @IsDetailsTab = 1 or ((@FormID = 13 AND cf.TempID = @TempID) OR ISNULL(@FormID,0) <> 13))
	AND (@IsPreview = 1 OR ((@IsDetailsTab = 1 AND ISNULL(cf.IsDisplayInDetails,0) = 1)OR(@IsDetailsTab = 0 AND ISNULL(cf.IsDisplayInDetails,0) = 0)))
	AND (@IsPreview = 1 OR @IsDetailsTab = 1 OR ((@EnableWebForms = 1 AND ISNULL(l.OrAlternative,0) = 1)
	OR (@EnableWebForms = 0 AND ISNULL(l.OrAlternative,0) = 0)))
)ss
Left join CustomFieldTable cfv
	on ss.CustomFieldID = cfv.CustomFieldID
Left join EntityDocument ed
	on cfv.CustomFieldValueID = ed.CustomFieldValueID
Left join Users cd
	on cfv.CreatedBy = cd.UserID
Left join Users md
	on cfv.ModifiedBy = md.UserID
Left join Users vd
	on cfv.VerifiedBy = vd.UserID
where
(
@IsPreview = 1
OR
@IsDetailsTab = 1
OR (@EnableWebForms = 1 AND @IsCustomize = 0 AND cfv.CustomFieldValueID IS NOT NULL)
OR (@EnableWebForms = 1 AND @IsCustomize = 1)
OR (@EnableWebForms = 0 AND @IsCustomize = 1)
OR (@EnableWebForms = 0 AND @IsCustomize = 0)
)
AND (@GroupID IS NULL OR ss.GroupID = @GroupID)
AND (@SubGroupID IS NULL OR ss.SubGroupID = @SubGroupID)
AND ((select COUNT(*) from @GroupIDs) = 0 OR ss.GroupID NOT IN (select GroupID from @GroupIDs))
GO