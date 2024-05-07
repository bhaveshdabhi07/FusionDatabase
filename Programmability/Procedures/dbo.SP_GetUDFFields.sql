SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetUDFFields]
@Start AS INT,
@Length AS INT,
@SortColumn AS INT,
@SortDir AS NVARCHAR(10),
@list UDFFieldList READONLY,
@FormID AS INT,
@Company AS NVARCHAR(MAX),
@CompanyName AS NVARCHAR(MAX),
@SearchAll AS NVARCHAR(MAX),
@FieldValue AS NVARCHAR(MAX),
@GroupIdArray AS VARCHAR(MAX),
@Ids AS VARCHAR(MAX)

as

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2018-11-05
Last modified by  :     BHAVESH DABHI
Last modified     :     2020-09-08
Comments          :     resolved the issue of duplicatig the fields

***************************************************************************/

Begin
 SET NOCOUNT ON

 DECLARE @temp TABLE (
 CustomFieldValueID int,
 EntityID int,
 EntityContactID int,
 CustomFieldID int,
 Value nvarchar(max),
 Company nvarchar(100),
 Contact nvarchar(100),
 Fieldname nvarchar(200),
 GroupName nvarchar(200),
 SubGroupName nvarchar(200),
 StaffName nvarchar(200))

DECLARE @FieldName varchar(200)
DECLARE @Value varchar(200)
DECLARE @ControlType varchar(200)
DECLARE @Value2 varchar(200)

DECLARE udfFields CURSOR

STATIC FOR

SELECT l.FieldName,l.[Value],l.[ControlType],l.[Value2] FROM @list l;

OPEN udfFields

 IF @@CURSOR_ROWS > 0
 BEGIN
	FETCH NEXT FROM udfFields INTO @FieldName,@Value,@ControlType,@Value2
	WHILE @@Fetch_status = 0
	BEGIN
		IF(@FormID = 1)
		BEGIN
			IF(@ControlType = 'DateTimePicker')
			BEGIN
				insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName)
				(select cfv.CustomFieldValueID,cfv.EntityID,0,cfv.CustomFieldID,cfv.Value,
				e.Company,null,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName from CustomFieldValues cfv
				join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
				left join Entity e on e.EntityID = cfv.EntityID
				left join Lookup l on cf.GroupID = l.LookupID
				left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
				where cf.Fieldname = @FieldName and
				cf.ControlType = @ControlType and
				([dbo].CompareDate(cfv.Value ,@Value , '>=') = 1 OR @Value is NULL) and 
				(([dbo].CompareDate(cfv.Value ,@Value2 , '<=') = 1 OR @Value2 is NULL)) 
				and (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
			    and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
				and (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
				and (@SearchAll IS NULL OR e.Company LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
				--and (cfv.EntityID = @Company OR @Company IS NULL)
			   and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
			END
			ELSE
			BEGIN
				insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName)
				(select cfv.CustomFieldValueID,cfv.EntityID,0,cfv.CustomFieldID,cfv.Value,
				e.Company,null,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName from CustomFieldValues cfv
				join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
				left join Entity e on e.EntityID = cfv.EntityID
				left join Lookup l on cf.GroupID = l.LookupID
				left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
				where cf.Fieldname = @FieldName and
				cfv.Value like '%'+@Value+'%'
				 and cf.ControlType = @ControlType 
				and (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
				--and (cfv.EntityID = @Company OR @Company IS NULL)
				  and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
				  and (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
				  and (@SearchAll IS NULL OR e.Company LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
			     and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
			END
		END
	 IF(@FormID = 2)
		BEGIN
			IF(@ControlType = 'DateTimePicker')
			BEGIN
				insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName)
				(select cfv.CustomFieldValueID,e.EntityID,cfv.EntityID as EntityContactID,cfv.CustomFieldID,cfv.Value,
				e.Company,ec.FirstName +' '+ec.Surname,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName from CustomFieldValues cfv
				join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
				left join EntityContact ec on ec.EntityContactID = cfv.EntityID
				left join Entity e on e.EntityID = ec.EntityID
				left join Lookup l on cf.GroupID = l.LookupID
				left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
				where cf.Fieldname = @FieldName and
				cf.ControlType = @ControlType and
				([dbo].CompareDate(cfv.Value ,@Value , '>=') = 1 OR @Value is NULL) and 
				(([dbo].CompareDate(cfv.Value ,@Value2 , '<=') = 1 OR @Value2 is NULL)) 
				and (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
				--and (cfv.EntityID = @Company OR @Company IS NULL)
				and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
				and (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
				and (@SearchAll IS NULL OR e.Company LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
			    and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
			END
			ELSE
			BEGIN
				insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName)
				(select cfv.CustomFieldValueID,e.EntityID,cfv.EntityID as EntityContactID,cfv.CustomFieldID,cfv.Value,
				e.Company,ec.FirstName +' '+ec.Surname,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName from CustomFieldValues cfv
				join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
				left join EntityContact ec on ec.EntityContactID = cfv.EntityID
				left join Entity e on e.EntityID = ec.EntityID
				left join Lookup l on cf.GroupID = l.LookupID
				left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
				where cf.Fieldname = @FieldName and cfv.Value like '%'+@Value+'%' and cf.ControlType = @ControlType 
				and (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
				--and (cfv.EntityID = @Company OR @Company IS NULL)
				and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
				and (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
				and (@SearchAll IS NULL OR e.Company LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
			    and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
			END
		END
		ELSE IF(@FormID = 3 OR @FormID = 4)
		BEGIN
			IF(@ControlType = 'DateTimePicker')
			BEGIN
				insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName)
				(select cfv.CustomFieldValueID,e.EntityID,cfv.EntityID as EntityContactID,cfv.CustomFieldID,cfv.Value,
				e.Company,ec.FirstName +' '+ec.Surname,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName from CustomFieldValues cfv
				join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
				left join LeadDetails ld on ld.LeadID = cfv.EntityID
				left join Entity e on e.EntityID = ld.EntityID
				left join EntityContact ec on ec.EntityContactID = ld.EntityContactID
				left join Lookup l on cf.GroupID = l.LookupID
				left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
				where cf.Fieldname = @FieldName and
				cf.ControlType = @ControlType and
				([dbo].CompareDate(cfv.Value ,@Value , '>=') = 1 OR @Value is NULL) and 
				(([dbo].CompareDate(cfv.Value ,@Value2 , '<=') = 1 OR @Value2 is NULL)) 
				and (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
				--and (cfv.EntityID = @Company OR @Company IS NULL) 
				and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
				and (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
				and (@SearchAll IS NULL OR e.Company LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
				and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
			END
			ELSE
			BEGIN
				insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName)
				(select cfv.CustomFieldValueID,e.EntityID,cfv.EntityID as EntityContactID,cfv.CustomFieldID,cfv.Value,
				e.Company,ec.FirstName +' '+ec.Surname,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName from CustomFieldValues cfv
				join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
				left join LeadDetails ld on ld.LeadID = cfv.EntityID
				left join Entity e on e.EntityID = ld.EntityID
				left join EntityContact ec on ec.EntityContactID = ld.EntityContactID
				left join Lookup l on cf.GroupID = l.LookupID
				left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
				where cf.Fieldname = @FieldName and cfv.Value like '%'+@Value+'%' and cf.ControlType = @ControlType 
				and (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
				--and (cfv.EntityID = @Company OR @Company IS NULL)
				and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
				and (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
				and (@SearchAll IS NULL OR e.Company LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
				 and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
			END
		END
		ELSE IF(@FormID = 9 OR @FormID = 18 OR @FormID = 19 OR @FormID = 22)
		BEGIN
			IF(@ControlType = 'DateTimePicker')
			BEGIN
				insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName,StaffName)
				(select cfv.CustomFieldValueID,s.StaffID,null,cfv.CustomFieldID,cfv.Value,
				null,null,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName,s.Firstname + ' ' + s.Surname from CustomFieldValues cfv
				join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
				left join Staff s on s.StaffID = cfv.EntityID
				left join Lookup l on cf.GroupID = l.LookupID
				left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
				where cf.Fieldname = @FieldName and
				cf.ControlType = @ControlType and
				([dbo].CompareDate(cfv.Value ,@Value , '>=') = 1 OR @Value is NULL) and 
				(([dbo].CompareDate(cfv.Value ,@Value2 , '<=') = 1 OR @Value2 is NULL)) 
				and (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
				--and (cfv.EntityID = @Company OR @Company IS NULL) 
				and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
				and (@CompanyName IS NULL OR (s.Firstname + ' ' + s.Surname) LIKE '%'+@CompanyName+'%')
				and (@SearchAll IS NULL OR (s.Firstname + ' ' + s.Surname) LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
				and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
			END
			ELSE
			BEGIN
				insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName,StaffName)
				(select cfv.CustomFieldValueID,s.StaffID,null,cfv.CustomFieldID,cfv.Value,
				null,null,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName,s.Firstname + ' ' + s.Surname from CustomFieldValues cfv
				join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
				left join Staff s on s.StaffID = cfv.EntityID
				left join Lookup l on cf.GroupID = l.LookupID
				left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
				where cf.Fieldname = @FieldName and cfv.Value like '%'+@Value+'%' and cf.ControlType = @ControlType 
				and (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
				--and (cfv.EntityID = @Company OR @Company IS NULL)
				and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
				and (@CompanyName IS NULL OR (s.Firstname + ' ' + s.Surname) LIKE '%'+@CompanyName+'%')
				and (@SearchAll IS NULL OR (s.Firstname + ' ' + s.Surname) LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
				 and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
			END
		END
		ELSE
		BEGIN
			IF(@ControlType = 'DateTimePicker')
			BEGIN
				insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName)
				(select cfv.CustomFieldValueID,e.EntityID,cfv.EntityID as EntityContactID,cfv.CustomFieldID,cfv.Value,
				e.Company,null,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName from CustomFieldValues cfv
				join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
				left join Entity e on e.EntityID = cfv.EntityID
				left join Lookup l on cf.GroupID = l.LookupID
				left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
				where cf.Fieldname = @FieldName and
				cf.ControlType = @ControlType and
				([dbo].CompareDate(cfv.Value ,@Value , '>=') = 1 OR @Value is NULL) and 
				(([dbo].CompareDate(cfv.Value ,@Value2 , '<=') = 1 OR @Value2 is NULL)) 
				and (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
				--and (cfv.EntityID = @Company OR @Company IS NULL)
				and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
				and (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
				and (@SearchAll IS NULL OR e.Company LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
				 and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
			END
			ELSE
			BEGIN
				insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName)
				(select cfv.CustomFieldValueID,e.EntityID,cfv.EntityID as EntityContactID,cfv.CustomFieldID,cfv.Value,
				e.Company,null,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName from CustomFieldValues cfv
				join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
				left join Entity e on e.EntityID = cfv.EntityID
				left join Lookup l on cf.GroupID = l.LookupID
				left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
				where cf.Fieldname = @FieldName and cfv.Value like '%'+@Value+'%' and cf.ControlType = @ControlType 
				and (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
				--and (cfv.EntityID = @Company OR @Company IS NULL)
				and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
				and (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
				and (@SearchAll IS NULL OR e.Company LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
				 and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
			END
		END
		FETCH NEXT FROM udfFields INTO @FieldName,@Value,@ControlType,@Value2
	END
 END
 ELSE
 BEGIN
	IF(@FormID = 1)
	BEGIN
		insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName)
		(select cfv.CustomFieldValueID,cfv.EntityID,0,cfv.CustomFieldID,cfv.Value,
		e.Company,null,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName from CustomFieldValues cfv
		join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
		left join Entity e on e.EntityID = cfv.EntityID
		left join Lookup l on cf.GroupID = l.LookupID
		left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
		where (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
		--and (cfv.EntityID = @Company OR @Company IS NULL)
		and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
		and (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
		and (@SearchAll IS NULL OR e.Company LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
		 and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
	END
	ELSE IF(@FormID = 2)
	BEGIN
		insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName)
		(select cfv.CustomFieldValueID,e.EntityID,cfv.EntityID as EntityContactID,cfv.CustomFieldID,cfv.Value,
		e.Company,ec.FirstName +' '+ec.Surname,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName from CustomFieldValues cfv
		join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
		left join EntityContact ec on ec.EntityContactID = cfv.EntityID
		left join Entity e on e.EntityID = ec.EntityID
		left join Lookup l on cf.GroupID = l.LookupID
		left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
		where (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
		--and (cfv.EntityID = @Company OR @Company IS NULL)
		and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
		and (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
		and (@SearchAll IS NULL OR e.Company LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
		 and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
	END
	ELSE IF(@FormID = 3 OR @FormID = 4)
	BEGIN
		insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName)
		(select cfv.CustomFieldValueID,e.EntityID,cfv.EntityID as EntityContactID,cfv.CustomFieldID,cfv.Value,
		e.Company,ec.FirstName +' '+ec.Surname,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName from CustomFieldValues cfv
		join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
		left join LeadDetails ld on ld.LeadID = cfv.EntityID
		left join Entity e on e.EntityID = ld.EntityID
		left join EntityContact ec on ec.EntityContactID = ld.EntityContactID
		left join Lookup l on cf.GroupID = l.LookupID
		left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
		where (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
		--and (cfv.EntityID = @Company OR @Company IS NULL)
		and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
		and (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
		and (@SearchAll IS NULL OR e.Company LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
		 and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
	END
	ELSE IF(@FormID = 9 OR @FormID = 18 OR @FormID = 19 OR @FormID = 22)
	BEGIN
		insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName,StaffName)
		(select cfv.CustomFieldValueID,s.StaffID,cfv.EntityID as EntityContactID,cfv.CustomFieldID,cfv.Value,
		null,null,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName,(s.Firstname + ' ' + s.Surname) from CustomFieldValues cfv
		join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
		left join Staff s on s.StaffID = cfv.EntityID
		left join Lookup l on cf.GroupID = l.LookupID
		left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
		where (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
		--and (cfv.EntityID = @Company OR @Company IS NULL)
		and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
		and (@CompanyName IS NULL OR (s.Firstname + ' ' + s.Surname) LIKE '%'+@CompanyName+'%')
		and (@SearchAll IS NULL OR (s.Firstname + ' ' + s.Surname) LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
		 and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
	END
	ELSE
	BEGIN
		insert @temp(CustomFieldValueID,EntityID,EntityContactID,CustomFieldID,Value,Company,Contact,Fieldname,GroupName,SubGroupName)
		(select cfv.CustomFieldValueID,e.EntityID,cfv.EntityID as EntityContactID,cfv.CustomFieldID,cfv.Value,
		e.Company,null,cf.Fieldname,l.Value as GroupName,ll.Value as SubGroupName from CustomFieldValues cfv
		join CustomFields cf on cf.CustomFieldID = cfv.CustomFieldID
		left join Entity e on e.EntityID = cfv.EntityID
		left join Lookup l on cf.GroupID = l.LookupID
		left join LinkLookup ll on cf.SubGroupID = ll.LinkLookupID 
		where (@GroupIdArray IS NULL OR  CharIndex(',' + convert(varchar, cf.GroupID) +',' ,  ',' + @GroupIdArray + ',') > 0)
		--and (cfv.EntityID = @Company OR @Company IS NULL)
		and (@Company IS NULL OR  CharIndex(',' + convert(varchar, cfv.EntityID) +',' ,  ',' + @Company + ',') > 0)
		and (@CompanyName IS NULL OR e.Company LIKE '%'+@CompanyName+'%')
		and (@SearchAll IS NULL OR e.Company LIKE '%'+@SearchAll+'%' OR l.Value LIKE '%'+@SearchAll+'%' OR ll.Value LIKE '%'+@SearchAll+'%'
				 OR cf.Fieldname LIKE '%'+@SearchAll+'%' OR cfv.Value LIKE '%'+@SearchAll+'%')
				and (@FieldValue IS NULL OR cfv.Value LIKE '%'+@FieldValue+'%')
		 and cfv.CapturedType = @FormID and (cfv.Value is not null AND cfv.Value != ''))
	END
 END
 
 CLOSE udfFields
 DEALLOCATE udfFields
 SET NOCOUNT OFF 

 SELECT * 
	FROM(
		SELECT ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.Company END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.Company END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Contact END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Contact END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.GroupName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.GroupName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.SubGroupName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.SubGroupName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.Fieldname END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.Fieldname END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Value END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Value END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.StaffName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.StaffName END desc
									  ) AS 'RowNumber',  * 
		FROM(
			select * from @temp where (@Ids IS NULL OR  CharIndex(',' + convert(varchar, CustomFieldValueID) +',' ,  ',' + @Ids + ',') > 0)
		) B
	)C
	
	WHERE C.RowNumber > @Start AND (C.RowNumber <= (@length+@Start) OR @Length = -1)

  SELECT COUNT(*) from @temp where (@Ids IS NULL OR  CharIndex(',' + convert(varchar, CustomFieldValueID) +',' ,  ',' + @Ids + ',') > 0)


End
GO