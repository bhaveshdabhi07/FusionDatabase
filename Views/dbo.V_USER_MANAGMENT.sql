SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_USER_MANAGMENT]
AS
SELECT UserID, FirstName, Surname, Username, Position, U.UserLevelID, UserLevel, Extension
FROM Users as U
LEFT OUTER JOIN (select UserLevelID, UserLevel from UserLevel)UL
ON UL.UserLevelID = U.UserLevelID
GO