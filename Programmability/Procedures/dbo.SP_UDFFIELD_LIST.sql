SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_UDFFIELD_LIST]    
(    
@Start AS INT,    
@Length AS INT,    
@SortBy as int ,    
@SortOrder as Nvarchar(max),  
@FieldText as nvarchar(max),  
@FormID as int,  
@Group as int,  
@SubGroup as int  
)    
as    
Begin    
Declare @Count int=0    
if @Length = -1 Set @Length = 2147483647    
    
 select @Count=COUNT(CustomFieldID)     
 from CustomFields     
    
    
 select @Count AS 'RowCount',cf.CustomFieldID,cff.DisplayName FormName,ug.Value 'Group',usg.Value SubGroup,cf.Fieldname,cf.FieldType,cf.ControlType,
 cf.[Order]
 from CustomFields cf    
 left join CustomFieldForms cff on cf.FormName = cff.formID     
 left join (select LookupID,Value from Lookup where Class='udGroups') ug on cf.GroupID=ug.LookupID    
 left join (select LinkLookupID,Value from LinkLookup where Class='udfsubgroup') usg on cf.SubGroupID=usg.LinkLookupID  
   
  where (usg.LinkLookupID=@SubGroup or @SubGroup is null)  
 and (cff.formID=@FormID or @FormID is null)  
 and ( ug.LookupID=@Group or @Group is null)  
 and (cf.Fieldname like '%'+@FieldText+'%' or @FieldText is null)  
  
  
 order by    
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'    
            THEN cf.FormName END ASC,    
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'    
            THEN cf.FormName END DESC,    
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'    
            THEN cff.DisplayName END ASC,    
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'    
            THEN cff.DisplayName END DESC,    
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'    
            THEN ug.Value END ASC,    
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'    
            THEN ug.Value END DESC,    
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'    
            THEN usg.Value END ASC,    
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'    
            THEN usg.Value END DESC,    
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'    
            THEN cf.Fieldname END ASC,    
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'    
            THEN cf.Fieldname END DESC,    
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'    
            THEN cf.FieldType END ASC,    
      CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'    
            THEN cf.FieldType END DESC,    
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'    
            THEN cf.ControlType END ASC,    
      CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'    
            THEN cf.ControlType END DESC,    
			CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'    
            THEN cf.[Order] END ASC,    
      CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'    
            THEN cf.[Order] END DESC,    
CASE WHEN @SortBy = 0      
            THEN cf.CustomFieldID END DESC    
OFFSET     @Start ROWS       -- skip 10 rows    
FETCH NEXT @Length ROWS ONLY    
end
GO