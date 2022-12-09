SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Get_Generic_WebHook]
(
	@UserModuleID int,
	@StatusID int,
	@RecordID int
)

/***************************************/
--Created By	:	Dylan and Freddy
--Created Date	:	2022-12-09 14:32

/***************************************/

AS

Select
	APIEndPoint + CONVERT(varchar,@RecordID)
From GenericWebHook
Where UserModuleID = @UserModuleID
AND StatusID = @StatusID
AND IsEnabled = 1
GO