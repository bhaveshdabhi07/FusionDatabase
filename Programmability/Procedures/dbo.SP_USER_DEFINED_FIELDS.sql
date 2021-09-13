SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_USER_DEFINED_FIELDS]
@EntityID nvarchar(max),
@FormName VARCHAR(500),
@FormID INT
as

--Created by : 
--Created date : 
--Modified by : BHAVESH DABHI
--Last modified : 2019/11/14	
--Comments    : Optimized the sp

Declare @CustomFieldTable Table  
(  
  CustomFieldValueID int,
  EntityID int,
  Value nvarchar(max),
  CustomFieldID int,
  ImagePath nvarchar(max)
) 

IF(@EntityID IS NOT NULL)
BEGIN
insert into @CustomFieldTable(CustomFieldValueID,EntityID,Value,CustomFieldID,ImagePath)
select CustomFieldValueID,cffv.EntityID,cffv.Value,cffv.CustomFieldID,cffv.ImagePath
from CustomFieldValues cffv
where (CharIndex(',' + convert(varchar, EntityID) + ',' ,  ',' + @EntityID + ',') > 0)
AND (CapturedType = @FormID or @FormID is null)
END


select ss.*,cfv.EntityID,ISNULL(cfv.Value,'') as FieldValue,
ISNULL(cfv.ImagePath,'') as ImagePath,cfv.CustomFieldValueID
 from 
(select 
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
cf.SignatureRequired,
cf.ImageRequired
from Lookup l 
join LinkLookup ll on l.LookupID = ll.LinkedTo
join CustomFields cf on cf.GroupID = l.LookupID and cf.SubGroupID = ll.LinkLookupID
join CustomFieldForms ff on ff.formID = cf.FormName
 where l.Class = 'udgroups' and ll.Class = 'udfsubgroup' and ff.formName = @FormName
 )ss 
 Left join @CustomFieldTable cfv on ss.CustomFieldID = cfv.CustomFieldID
GO