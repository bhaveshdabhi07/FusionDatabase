SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Get_Short_Entities]
	@UserID int = 0
AS
-- =============================================
-- Author:			Jarod Hardouin
-- Create date:		2023/10/09
-- Description:		Gets all EntityID, AccountNum, and Company for a specified UserID
-- Last modified:	N/a
-- Last change:		N/a
-- =============================================

	SELECT
		E.EntityID,
		ISNULL(E.accountnum, '') AS [AccountNum],
		E.Company
	FROM Entity E
	LEFT JOIN EntityDivision ED
		ON ED.EntityID = E.EntityID
	LEFT JOIN UserDivisions UD
		ON UD.DivisionID = ED.DivisionID AND UD.UserID = @UserID
	WHERE UD.UserDivisionID IS NOT NULL AND
		(ISNULL(E.IsSupplier, 0) = 0)
		AND (ISNULL(E.InActive,0) = 0)
		AND (ISNULL(E.accountnum, '') <> '' AND ISNULL(E.Company, '') <> '')
	ORDER BY E.LegalName
GO