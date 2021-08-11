SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create Procedure [dbo].[SP_UDFMAPPING_LIST]
(  
@Start AS INT,  
@Length AS INT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max)
)  
as  
Begin  
Declare @Count int=0  
  
 select @Count=COUNT(UDFMappingID)   
 from UDFMapping   
  
  
 select @Count AS 'RowCount',um.UDFMappingID,um.SPName,um.UDFSubGroupID,usg.Value UDFSubGroup
 from UDFMapping um    
 left join (select LinkLookupID,Value from LinkLookup where Class='udfsubgroup') usg on um.UDFSubGroupID=usg.LinkLookupID
 order by  
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'  
            THEN usg.Value END ASC,  
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'  
            THEN usg.Value END DESC,  
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'  
            THEN um.SPName END ASC,  
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'  
            THEN um.SPName END DESC,  
CASE WHEN @SortBy = 0    
            THEN um.UDFMappingID END DESC  
OFFSET     @Start ROWS       -- skip 10 rows  
FETCH NEXT @Length ROWS ONLY  
end
GO