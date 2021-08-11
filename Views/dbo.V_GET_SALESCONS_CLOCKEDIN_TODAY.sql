SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[V_GET_SALESCONS_CLOCKEDIN_TODAY]
AS
SELECT DISTINCT

      ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') AS SalesCon,
	  S.StaffPicture

FROM User_clockIn CL

LEFT JOIN Users U

      ON U.UserID = Cl.UserID

LEFT JOIN Staff S

      ON S.StaffID = U.StaffID

WHERE ISNULL(S.isActive,0) = 1

            AND ISNULL(S.isSalesConsultant,0) = 1

            AND CONVERT(DATE,CL.clockin) = CONVERT(DATE,GETDATE())
GO