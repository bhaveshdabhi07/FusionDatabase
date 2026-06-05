SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_TodaysActivityCalc]
AS

SELECT
    MM.LineID,
    CASE
        WHEN TRY_CAST(L.Info AS FLOAT) IS NULL
             OR TRY_CAST(L.Info AS FLOAT) = 0
        THEN 0

        ELSE
            ROUND(
                CAST(MM.Additional8 AS FLOAT) *
                POWER(
                    2.0,
                    CASE
                        WHEN (
                            (-1.0 * DATEDIFF(DAY, MM.Additional11, GETDATE()))
                            / TRY_CAST(L.Info AS FLOAT)
                        ) > 100
                        THEN 100

                        WHEN (
                            (-1.0 * DATEDIFF(DAY, MM.Additional11, GETDATE()))
                            / TRY_CAST(L.Info AS FLOAT)
                        ) < -100
                        THEN -100

                        ELSE (
                            (-1.0 * DATEDIFF(DAY, MM.Additional11, GETDATE()))
                            / TRY_CAST(L.Info AS FLOAT)
                        )
                    END
                ),
                2
            )
    END AS TodaysActivity
FROM AccMANUFACTURE_MATERIALS MM
LEFT JOIN Lookup L
    ON MM.Additional3 = L.Value
   AND L.Class = 'STKAdditional5';
GO