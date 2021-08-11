SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create Procedure [dbo].[SP_SPMAPPING_LIST]
(  
@Start AS INT,  
@Length AS INT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max),
@ModuleList as DropdownList readonly
)  
as  
Begin  

Declare @Count int=0  
  
 select @Count=COUNT(SPMappingID)   
 from SPMapping   
  
  
 select @Count AS 'RowCount',sm.SPMappingID,sm.SPName,sm.ModuleID,ml.Name Module
 from SPMapping sm 
 left join @ModuleList ml on ml.ID=sm.ModuleID
 order by  
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'  
            THEN ml.Name END ASC,  
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'  
            THEN ml.Name END DESC,  
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'  
            THEN sm.SPName END ASC,  
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'  
            THEN sm.SPName END DESC,  
CASE WHEN @SortBy = 0    
            THEN sm.SPMappingID END DESC  
OFFSET     @Start ROWS       -- skip 10 rows  
FETCH NEXT @Length ROWS ONLY  
end
GO