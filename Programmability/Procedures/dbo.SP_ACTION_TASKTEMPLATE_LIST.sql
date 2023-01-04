SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_ACTION_TASKTEMPLATE_LIST]
(  
@Start AS INT,  
@Length AS INT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max),
@ActionTypeID int,
@ActionBoardID int
)  
as  
Begin  
Declare @Count int=0  

Select att.ActionTaskTemplateID,att.ActionBoardName,att.ActionTypeName,att.TaskTypeName,att.TaskTypeColor,att.DueDate,
att.ActionTaskStatusName,att.ActionTaskStatusColor into  #TaskTemplates
from V_ACTION_TASK_TEMPLATE att
where (@ActionTypeID is null or att.ActionTypeID=@ActionTypeID) and
(@ActionBoardID is null or att.ActionBoardID=@ActionBoardID)
  
 select @Count=COUNT(ActionTaskTemplateID)   
 from #TaskTemplates   
  
  
 select @Count AS 'RowCount',* 
 from #TaskTemplates
 order by  
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'  
            THEN ActionBoardName END ASC,  
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'  
            THEN ActionBoardName END DESC,  
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'  
            THEN ActionTypeName END ASC,  
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'  
            THEN ActionTypeName END DESC,  
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'  
            THEN TaskTypeName END ASC,  
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'  
            THEN TaskTypeName END DESC,  
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'  
            THEN DueDate END ASC,  
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'  
            THEN DueDate END DESC,  
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'  
            THEN ActionTaskStatusName END ASC,  
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'  
            THEN ActionTaskStatusName END DESC,  
CASE WHEN @SortBy = 0    
            THEN ActionTaskTemplateID END DESC  
OFFSET     @Start ROWS       -- skip 10 rows  
FETCH NEXT @Length ROWS ONLY  
end  
GO