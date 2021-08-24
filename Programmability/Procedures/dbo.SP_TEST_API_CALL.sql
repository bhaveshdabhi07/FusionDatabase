SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_TEST_API_CALL]
(
	@CurrentDate datetime,
	@CompName varchar(max)
)

AS

Select * From Entity Where DateAdded > @CurrentDate AND @CompName IS NULL OR Company LIKE '%' + @CompName + '%'
GO