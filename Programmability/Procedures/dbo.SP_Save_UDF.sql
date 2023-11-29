SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Save_UDF] (@Company VARCHAR(100), @CustomFieldID INT, @CustomForm INT,
@CapturedType INT, @TempID INT,@Value VARCHAR(max))
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2023/11/28
Last modified by  :    
Last modified     :    

***************************************************************************/
BEGIN

declare @entity_id INT = (Select Top 1 EntityID From Entity Where Company = @Company)

INSERT INTO CustomFieldValues(EntityID, CustomFieldID, CustomForm, CapturedType,tempID, Value)
VALUES (@entity_id, @CustomFieldID, @CustomForm,@CapturedType,@TempID, @Value)
Declare @udf_id INT = SCOPE_IDENTITY()

SELECT @udf_id
END
GO