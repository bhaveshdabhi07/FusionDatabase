SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE Function [dbo].[RISKSURGELIGHTNING PROTECTION](@ID as int) Returns Varchar(8000)
AS
BEGIN
DECLARE 
@templatename VARCHAR(500) ,
@NameCollection VARCHAR(8000)
DECLARE db_cursor CURSOR FOR  

select DISTINCT
CASE 
		WHEN 
			ISNULL(ItemPrompt,'') LIKE '%Power surge / lightning protection on Cellphones  %'
		THEN 'Cellphones'
		WHEN 
			ISNULL(ItemPrompt,'') LIKE '%Power surge / lightning protection on Computer Equipment   %'
		THEN 'Computer Equipment'
		WHEN 
			ISNULL(ItemPrompt,'') LIKE '%Power surge / lightning protection on Home Entertainment System  %'
		THEN 'Home Entertainment Systems'
		WHEN 
			ISNULL(ItemPrompt,'') LIKE '%Power surge / lightning protection on Micorwaves  %'
		THEN 'Micorwaves'
	END  AS [Desc]
from   Risk_Assessment_Section RAS   WITH(NOLOCK) 
LEFT JOIN (SELECT RiskAssessmentSectionID,RiskAssessmentCategoryID,CategoryName from Risk_Assessment_Category WITH(NOLOCK)) RAC    
	ON RAC.RiskAssessmentSectionID = RAS.RiskAssessmentSectionID  
LEFT JOIN (SELECT SelectedAnswer,RiskAssessmentCategoryID,ItemPrompt,[Description],[Qty],[Price] from Risk_Assessment_Item     WITH(NOLOCK)) RAI
	ON RAI.RiskAssessmentCategoryID = RAC.RiskAssessmentCategoryID	
where RAC.CategoryName = 'SECURITY SYSTEMS' and ISNULL(RAI.SelectedAnswer,'')  + ISNULL([Description],'') + ISNULL([Price],'') + ISNULL([Qty],'') like '%Yes%'
AND RAS.RiskAssessmentID = @ID

OPEN db_cursor   
FETCH NEXT FROM db_cursor INTO @templatename   

set @NameCollection = ''

WHILE @@FETCH_STATUS = 0   
BEGIN   

       SET  @NameCollection = @NameCollection + @templatename + ' ,'
       FETCH NEXT FROM db_cursor INTO @templatename   
END   

CLOSE db_cursor  

DEALLOCATE db_cursor

return  @NameCollection
END
GO