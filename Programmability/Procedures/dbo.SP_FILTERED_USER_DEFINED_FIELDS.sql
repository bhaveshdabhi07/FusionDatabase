SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_FILTERED_USER_DEFINED_FIELDS]
@FormName VARCHAR(500),
@FormID INT,
@EnableWebForms bit = 0
as
--Created by :	Bhavesh Dabhi
--Created date : 01/07/2024
--Modified by : 
--Last modified : 
--Comments : 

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
	where CapturedType = @FormID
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
	cf.ListItems,
	cf.qfType,
	ff.formID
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
	AND ((@EnableWebForms = 1 AND ISNULL(l.OrAlternative,0) = 1)
	OR (@EnableWebForms = 0 AND ISNULL(l.OrAlternative,0) = 0))
)ss
Left join CustomFieldTable cfv
	on ss.CustomFieldID = cfv.CustomFieldID
where cfv.CustomFieldValueID IS NOT NULL
GO