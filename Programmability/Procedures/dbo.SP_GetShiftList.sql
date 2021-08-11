SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GetShiftList]
(
	@Start AS INT,
	@Length AS INT,
	@SortColumn AS INT,
	@SortDir AS NVARCHAR(10),
	@UserID AS INT,
	@ShiftType AS INT,
	@ShiftName AS NVARCHAR(MAX),
	@StartDate AS DATETIME,
	@EndDate AS DATETIME,
	@IsAdmin AS BIT,
	@ShiftIDs AS NVARCHAR(MAX)
)
AS
GO