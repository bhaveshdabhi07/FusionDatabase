SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE VIEW [dbo].[V_GET_SALESCONS_NOT_CLOCKEDIN_TODAY]
AS
SELECT DISTINCT

      ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') AS SalesCon,
	  S.StaffPicture

FROM Staff S

LEFT JOIN Users U

      ON S.StaffID = U.StaffID

LEFT JOIN User_clockIn CL

      ON U.UserID = Cl.UserID

            AND CONVERT(DATE,CL.clockin) = CONVERT(DATE,GETDATE())

WHERE ISNULL(S.isActive,0) = 1

            AND ISNULL(S.isSalesConsultant,0) = 1

            AND CL.ID IS NULL
GO