SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GetProcedureNames]
AS
----------------------------------
--Created By : Dylan Auton
--Created Date : 2019/04/24
--Modified By: Dylan Auton
--Modified Date: 2019/04/24
-----------------------------------
SELECT 
id, 
replace(replace([name], 'SP_Automated', ''),'_',' ') as [EmailType]
FROM sys.sysobjects 
WHERE [type] = 'P'
AND name LIKE 'SP_Automated%'
GO