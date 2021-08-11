SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[GetContactSourceInfo] (@ContactSourceInfoID INT) AS

SELECT ContactSourceInfoID, [Server], [Database], [Table], IdentityField, FirstnameField, LastnameField,
EmailField
FROM ContactSourceInfo
WHERE ContactSourceInfoID = @ContactSourceInfoID
GO