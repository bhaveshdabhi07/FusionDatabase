SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Function [dbo].[RISKADDFEATURES](@ID as int) Returns Varchar(8000)
AS
BEGIN
DECLARE 
@templatename VARCHAR(500) ,
@NameCollection VARCHAR(8000)
DECLARE db_cursor CURSOR FOR  

select DISTINCT
isnull(ItemPrompt,'') + ISNULL(' ' + RAI.SelectedAnswer,'')  + ISNULL(': ' + [Description],'') + Char(13)
from   Risk_Assessment_Section RAS   WITH(NOLOCK) 
LEFT JOIN (SELECT 
RiskAssessmentSectionID,
RiskAssessmentCategoryID,
CategoryName 
from Risk_Assessment_Category WITH(NOLOCK)) RAC    
ON RAC.RiskAssessmentSectionID = RAS.RiskAssessmentSectionID  
LEFT JOIN (SELECT 
convert(varchar,SelectedAnswer) as [SelectedAnswer],
RiskAssessmentCategoryID,
convert(varchar,ItemPrompt) as [ItemPrompt],
convert(varchar,[Description]) as [Description],
convert(varchar,[Qty]) as[Qty],
convert(varchar,[Price]) as [Price]
from Risk_Assessment_Item     WITH(NOLOCK)) RAI
ON RAI.RiskAssessmentCategoryID = RAC.RiskAssessmentCategoryID	
where (RAC.CategoryName = 'ADDITIONAL FEATURES' OR RAC.CategoryName = 'FEATURES') 
AND ItemPrompt NOT LIKE '%Borehole%'
AND ItemPrompt NOT LIKE '%Carport%'
AND ItemPrompt NOT LIKE '%Electricity%'
AND ISNULL(RAI.SelectedAnswer,'')  + ISNULL([Description],'') + ISNULL([Price],'') + ISNULL([Qty],'') <> ''
AND [Description] <> ''
AND RAS.RiskAssessmentID = @ID

OPEN db_cursor   
FETCH NEXT FROM db_cursor INTO @templatename   

set @NameCollection = ''

WHILE @@FETCH_STATUS = 0   
BEGIN   

       SET  @NameCollection = @NameCollection + @templatename + ' '
       FETCH NEXT FROM db_cursor INTO @templatename   
END   

CLOSE db_cursor  

DEALLOCATE db_cursor

return  @NameCollection
END
GO