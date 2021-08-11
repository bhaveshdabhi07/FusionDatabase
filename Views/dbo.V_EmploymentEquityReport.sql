SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_EmploymentEquityReport]
AS
 SELECT
  S.Firstname,
  S.Surname,
  LOccLev.Value AS [Occ. Level],
  LCit.Value AS [Citizenship],
  LGender.Value AS [Gender],
  LEth.Value AS [Ethnicity],
  CASE WHEN ISNULL(S.isActive,0) = 1 THEN 'Yes' ELSE 'No' END AS [Is Active],
  s.DateEmployed AS [Date Employed]
FROM Staff S
LEFT JOIN Lookup LOccLev ON LOccLev.LookupID = S.OccLevel
LEFT JOIN Lookup LCit ON LCit.LookupID = S.Citizenship
LEFT JOIN Lookup LGender ON LGender.LookupID = S.Gender
LEFT JOIN Lookup LEth ON LEth.LookupID = S.Ethnicity
GO