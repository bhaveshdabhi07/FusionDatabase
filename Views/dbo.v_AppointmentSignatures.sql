SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[v_AppointmentSignatures]
AS
SELECT
AppointmentID
,EntityID
,[Signature]
,SignOffDate
FROM Appointment

GO