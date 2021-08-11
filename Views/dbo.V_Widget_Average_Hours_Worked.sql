SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[V_Widget_Average_Hours_Worked]
AS
SELECT

      ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') AS SalesCon,
	  S.StaffPicture,
      ROUND((CAST(SUM(ISNULL(DATEDIFF(HOUR,CL.clockin,Cl.ClockOut),0)) AS FLOAT) / CAST(COUNT(CL.ID) AS FLOAT)),2) AS AVGHours

FROM User_clockIn CL

LEFT JOIN Users U

      ON U.UserID = Cl.UserID

LEFT JOIN Staff S

      ON S.StaffID = U.StaffID

WHERE ISNULL(S.isActive,0) = 1

            AND ISNULL(S.isSalesConsultant,0) = 1

GROUP BY ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,''),S.StaffPicture
GO