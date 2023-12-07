SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Save_UDF] (@ID INT, @CustomFieldID INT, @CustomForm INT,
@CapturedType INT, @TempID INT,@Value VARCHAR(max))
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2023/11/28
Last modified by  :     Mubin Saiyed
Last modified     :     2023/12/07

***************************************************************************/
BEGIN

INSERT INTO CustomFieldValues(EntityID, CustomFieldID, CustomForm, CapturedType,tempID, Value)
VALUES (@ID, @CustomFieldID, @CustomForm,@CapturedType,@TempID, @Value)
Declare @udf_id INT = SCOPE_IDENTITY()

SELECT @udf_id
END
GO