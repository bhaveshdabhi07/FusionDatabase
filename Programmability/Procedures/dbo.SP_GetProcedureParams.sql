SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GetProcedureParams](@SPNAME AS VARCHAR(500))
AS
----------------------------------
--Created By : Dylan Auton
--Created Date : 2019/04/24
--
--
-----------------------------------
--DECLARE @SPNAME AS VARCHAR(500) = 'SP_Stock_SN_Availability'
SELECT   
   name AS [Name],  
   type_name(user_type_id) AS [Type],  
   max_length AS [Length]
FROM sys.parameters 
WHERE object_id = object_id('dbo.' + @SPNAME)
ORDER BY parameter_id
GO