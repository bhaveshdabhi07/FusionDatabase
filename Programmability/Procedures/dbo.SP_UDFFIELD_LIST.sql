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
@SubGroup as int,
@InActive as bit
)    
as    
/***************************************************************************
Created by        :     ??
Created date      :     ??
Last modified by  :     Hashir
Last modified     :     2024/12/24
Comments		  :		Fixed Count Issue
***************************************************************************/

Begin    
Declare @Count int=0    
if @Length = -1 Set @Length = 2147483647    

-- Count Query    
SELECT @Count = COUNT(cf.CustomFieldID)
FROM CustomFields cf
LEFT JOIN CustomFieldForms cff ON cf.FormName = cff.formID
LEFT JOIN (SELECT LookupID, Value FROM Lookup WHERE Class = 'udGroups') ug ON cf.GroupID = ug.LookupID
LEFT JOIN (SELECT LinkLookupID, Value FROM LinkLookup WHERE Class = 'udfsubgroup') usg ON cf.SubGroupID = usg.LinkLookupID
WHERE 
    (usg.LinkLookupID = @SubGroup OR @SubGroup IS NULL)
    AND (cff.formID = @FormID OR @FormID IS NULL)
    AND (ug.LookupID = @Group OR @Group IS NULL)
    AND (cf.Fieldname LIKE '%' + @FieldText + '%' OR @FieldText IS NULL);   
    
    
 select @Count AS 'RowCount',cf.CustomFieldID,cff.DisplayName FormName,ug.Value 'Group',usg.Value SubGroup,cf.Fieldname,cf.FieldType,cf.ControlType,
 cf.[Order],cf.SignatureRequired,cf.ImageRequired,cf.FieldDescription,cf.ListItems,cf.InActive
 from CustomFields cf    
 left join CustomFieldForms cff on cf.FormName = cff.formID     
 left join (select LookupID,Value from Lookup where Class='udGroups') ug on cf.GroupID=ug.LookupID    
 left join (select LinkLookupID,Value from LinkLookup where Class='udfsubgroup') usg on cf.SubGroupID=usg.LinkLookupID  
   
  where (usg.LinkLookupID=@SubGroup or @SubGroup is null)  
 and (cff.formID=@FormID or @FormID is null)  
 and ( ug.LookupID=@Group or @Group is null)  
 and (cf.Fieldname like '%'+@FieldText+'%' or @FieldText is null)  
 and (@InActive is null or cf.InActive=@InActive) 
 order by    
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'    
            THEN cf.FormName END ASC,    
CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'    
            THEN cf.FormName END DESC,      
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'    
            THEN ug.Value END ASC,    
CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'    
            THEN ug.Value END DESC,    
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'    
            THEN usg.Value END ASC,    
CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'    
            THEN usg.Value END DESC,    
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'    
            THEN cf.Fieldname END ASC,    
CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'    
            THEN cf.Fieldname END DESC,    
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'    
            THEN cf.FieldType END ASC,    
CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'    
            THEN cf.FieldType END DESC,    
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'    
            THEN cf.ControlType END ASC,    
CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'    
            THEN cf.ControlType END DESC,    
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'    
            THEN cf.[Order] END ASC,    
CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'    
            THEN cf.[Order] END DESC,    
	CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'    
            THEN cf.InActive END ASC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'    
            THEN cf.InActive END DESC,    
CASE WHEN @SortBy = 0      
            THEN cf.CustomFieldID END DESC    
OFFSET     @Start ROWS       -- skip 10 rows    
FETCH NEXT @Length ROWS ONLY    

 
end
GO