SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_DEFAULT_SEARCH]
@UserLevelID int = null,
@Module varchar(500),
@Pages varchar(500),
@SearchPage varchar(500),
@Controls nvarchar(max)
AS
/***************************************************************************
Created by        :      
Created date      :     
Last modified by  :     Mubin Saiyed
Last modified     :     2024/08/13
Comments		  :		Multiple Pages condition added
***************************************************************************/
SELECT iif(value='',null,value) ModulePage into #Pages FROM STRING_SPLIT(@Pages,',')

select 
ols.LabelID,
dps.DefaultSearchID,
ISNULL(dps.IsDefault,0) as isDefault,
ISNULL(dps.Position,1) as Position,
ols.Description as LabelName,
ISNULL(dps.NewLabelName,ols.LabelName) as NewLabelName,
ISNULL(dps.IsHidden,0) as IsHidden,
ISNULL(dps.IsDisable,0) as IsDisable,
ISNULL(dps.DefaultValue,'') as DefaultValue
from OnlineLabelSetup ols
join #Pages pg on ols.Page=pg.ModulePage
left join (select * from DefaultPageSearch where ((@UserLevelID IS NULL AND UserLevelID IS NULL) OR (@UserLevelID IS NOT NULL AND UserLevelID = @UserLevelID)) AND PageName = @SearchPage) dps on ols.LabelID = dps.LabelID
where ols.Module = @Module 
AND (@Controls IS NULL OR CharIndex(',' + RTRIM(LTRIM(ols.Description)) + ',' ,  ',' + @Controls + ',') > 0)
order by ISNULL(dps.Position,1),ols.Description
GO