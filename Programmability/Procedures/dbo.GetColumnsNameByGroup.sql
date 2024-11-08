SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[GetColumnsNameByGroup]  
@GroupId int,  
@Class nvarchar(100)  
AS  
/***************************************************************************  
Created by        :       
Created date      :       
Last modified by  :     Bhavesh Dabhi
Last modified     :     08/11/2024
Comments    :			Changed color logic for status
***************************************************************************/ 
BEGIN  

;with _getActionColumnsName as
(
    select  am.StatusID,am.Position,l.Value as StatusName,am.isHidden,l.LookupID,ISNULL(am.Color,l.Colour) as StatusColor,am.isShowInBottomBar,am.UseCustomColor  ,
        row_number() over(partition by am.StatusID order by StatusMappingID desc) as rownum
    from Lookup l join ActionStatusMapping am  
on l.LookupID=am.StatusID and am.ActionGroupID=@GroupId  
where LOWER(l.Class) = @Class
)
select
   StatusID,Position,StatusName,isHidden,LookupID,StatusColor,isShowInBottomBar,UseCustomColor  
from _getActionColumnsName 
where rownum = 1



END  
GO