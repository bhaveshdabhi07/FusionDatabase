SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetAmountAccepted] (@pipelineID int)  
RETURNS decimal(20,2) AS  
BEGIN 

Declare @total decimal(20,2)

set @total = (select sum(Amount) From SalesPipelineDetailAccepted
Where PipelineID = @pipelineID)

Return @total

END
GO