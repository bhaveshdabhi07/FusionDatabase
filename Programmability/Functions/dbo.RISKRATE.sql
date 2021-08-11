SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE Function [dbo].[RISKRATE](@ID as int,@var as varchar) Returns MONEY
AS
BEGIN
DECLARE
@Rate MONEY

	SET @Rate = (
	select 
		SUM(Price) AS [Desc]
	from  Risk_Assessment_Section RAS   WITH(NOLOCK) 
		LEFT JOIN (
		SELECT 
			RiskAssessmentSectionID,
			RiskAssessmentCategoryID,
			CategoryName 
		from Risk_Assessment_Category WITH(NOLOCK)
		) RAC ON RAC.RiskAssessmentSectionID = RAS.RiskAssessmentSectionID  
		LEFT JOIN (
		SELECT 
			SelectedAnswer,
			RiskAssessmentCategoryID,
			ItemPrompt,
			Price 
		from Risk_Assessment_Item WITH(NOLOCK)
		) RAI ON RAI.RiskAssessmentCategoryID = RAC.RiskAssessmentCategoryID	
		where (RAC.CategoryName IN ( @var))
		AND RAS.RiskAssessmentID = @ID 
		GROUP BY RAS.RiskAssessmentID)
 
return  @Rate
END
GO