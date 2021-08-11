SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_SnifferAutoAllocateTicket](@TicketID INT,@AutoAllocateMethod vARCHAR(50)) AS
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
--Created By    : Dylan Auton
--Created Date  : 2020/03/20 11:47
--Modified By   : dylan
--Modified Date : 2020/12/15
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
--DECLARE @TicketID INT = 62330
--DECLARE @AutoAllocateMethod vARCHAR(50) = 'Round'

SET NOCOUNT ON

DECLARE @USerID INT
DECLARE @TickeTypeID INT
DECLARE @AutoAssignToken INT

SET @TickeTypeID = (SELECT TicketType FROM Tickets WHERE TicketID = @TicketID)

---------------------------------------------------------------------------------------------------
--setup variable required
INSERT INTO CRMSetup (Description, Variable, custValue)
SELECT
A.Description,
A.Variable,
A.custValue
FROM
(
SELECT
L.Value AS [Description],
'TicketAutoAssignToken' AS Variable,
0 AS custValue
FROm Lookup L
WHERE L.Class = 'TicketType'

UNION ALL

SELECT
'' AS [Description],
'TicketAutoAssignToken' AS Variable,
0 AS custValue
)A
LEFT JOIN CRMSetup CRM
ON CRM.Description = A.Description AND
CRM.Variable = A.Variable
WHERE CRM.crmSetupID IS NULL

SET @AutoAssignToken = (SELECT TOP 1 ISNULL(CustValue,0) FROm CRMSetup WHERE Variable = 'TicketAutoAssignToken' AND Description = ISNULL((SELECT TOP 1 Value FROM lookup WHERE LookupID = @TickeTypeID),''))
---------------------------------------------------------------------------------------------------




IF ISNULL(@AutoAllocateMethod,'Even') = 'Even'
BEGIN
--this is in the event that the max user was reached, but for whatever reason the robin was not reset (users logging off etc)
--reset the round robin if this is the last user
UPDATE CRM SET custValue = 0
FROM CRMSetup CRM
LEFT JOIN (SELECT
MAX(USerID) AS USerID
FROM User_clockIn CI
LEFT JOIN User_clockInPause CP
ON Cp.User_clockInId = CI.ID
WHERE
ClockOut IS NULL
AND CP.User_clockInPauseId IS NULL
AND (CI.userID IN (SELECT USerID FROm LookupUsers WHERE LookupID = @TickeTypeID) OR @TickeTypeID IS NULL))CL
ON CL.USerID = @AutoAssignToken
WHERE Variable = 'TicketAutoAssignToken'
AND Description = ISNULL((SELECT TOP 1 Value FROM lookup WHERE LookupID = @TickeTypeID),'')
AND CL.USerID IS NOT NULL


SET @USerID = (SELECT TOP 1 USERID FROM
                                    (
SELECT UserID,
SUM(total) As total
FROM(
                                          SELECT
                                                CI.USerID,
                                                Count(T.TicketID) as total
                                          FROM User_clockIn CI
                                          LEFT JOIN User_clockInPause CP
                                                ON Cp.User_clockInId = CI.ID
                                          LEFT JOIN Tickets T
                                                ON T.USerID = CI.UserID
                                          WHERE ClockOut IS NULL
                                                AND CP.User_clockInPauseId IS NULL
                                                AND ISNULL(T.isComplete,0) <> 1
                                                AND (CI.userID IN (SELECT USerID FROm LookupUsers WHERE LookupID = @TickeTypeID) OR @TickeTypeID IS NULL)
                                          GROUP BY CI.UserID

  UNION ALL

  SELECT
                                                USerID,
                                                0
  FROM User_clockIn CI
  LEFT JOIN User_clockInPause CP
                                                ON Cp.User_clockInId = CI.ID
  WHERE
ClockOut IS NULL
                                                AND CP.User_clockInPauseId IS NULL
AND (CI.userID IN (SELECT USerID FROm LookupUsers WHERE LookupID = @TickeTypeID) OR @TickeTypeID IS NULL)
)B
GROUP BY UserID
                                    ) A
                    
                     ORDER BY total ASC)
END

ELSE IF ISNULL(@AutoAllocateMethod,'Even') = 'Round'
BEGIN
SET @USerID = (SELECT TOP 1 USERID FROM
(
SELECT DISTINCT
USerID
FROM User_clockIn CI
LEFT JOIN User_clockInPause CP
ON Cp.User_clockInId = CI.ID
WHERE
ClockOut IS NULL
AND CP.User_clockInPauseId IS NULL
AND (CI.userID IN (SELECT USerID FROm LookupUsers WHERE LookupID = @TickeTypeID) OR @TickeTypeID IS NULL)
)B
WHERE USerID > @AutoAssignToken
ORDER BY USERID ASC
)

--to combat getting stuck on last user
IF @USerID IS NULL
BEGIN
SET @USerID = (SELECT TOP 1 USERID FROM
(
SELECT DISTINCT
USerID
FROM User_clockIn CI
LEFT JOIN User_clockInPause CP
ON Cp.User_clockInId = CI.ID
WHERE
ClockOut IS NULL
AND CP.User_clockInPauseId IS NULL
AND (CI.userID IN (SELECT USerID FROm LookupUsers WHERE LookupID = @TickeTypeID) OR @TickeTypeID IS NULL)
)B
WHERE USerID = @AutoAssignToken
ORDER BY USERID ASC
)
END

--set the last user
UPDATE CRMSetup SET custValue = @USerID
WHERE Variable = 'TicketAutoAssignToken' AND
Description = ISNULL((SELECT TOP 1 Value FROM lookup WHERE LookupID = @TickeTypeID),'')
AND @USerID IS NOT NULL

--reset the round robin if this is the last user
UPDATE CRM SET custValue = 0
FROM CRMSetup CRM
LEFT JOIN (SELECT
MAX(USerID) AS USerID
FROM User_clockIn CI
LEFT JOIN User_clockInPause CP
ON Cp.User_clockInId = CI.ID
WHERE
ClockOut IS NULL
AND CP.User_clockInPauseId IS NULL
AND (CI.userID IN (SELECT USerID FROm LookupUsers WHERE LookupID = @TickeTypeID) OR @TickeTypeID IS NULL))CL
ON CL.USerID = @USerID
WHERE Variable = 'TicketAutoAssignToken'
AND Description = ISNULL((SELECT TOP 1 Value FROM lookup WHERE LookupID = @TickeTypeID),'')
AND CL.USerID IS NOT NULL

END

--SELECT @USerID
UPDATE Tickets SET userID = @USerID WHERE ticketID = @TicketID


--wierd shit happening, this is to find out why
INSERT INTO EventLog(LogTime, Event,Descr)
SELECT
GETDATE(),
'[SP_SnifferAutoAllocateTicket]',
'The last user assigned to was :' + CAST(@AutoAssignToken AS VARCHAR(10))

INSERT INTO EventLog(LogTime, Event,Descr)
SELECT
GETDATE(),
'[SP_SnifferAutoAllocateTicket]',
'The Logged in users for this type(' + CAST(@TickeTypeID AS VARCHAR(10)) + ') are :' +
STUFF( (SELECT
',' + CAST(CI.USerID AS VARCHAR(10))
FROM User_clockIn CI
LEFT JOIN User_clockInPause CP
ON Cp.User_clockInId = CI.ID
WHERE ClockOut IS NULL
AND CP.User_clockInPauseId IS NULL
AND (CI.userID IN (SELECT USerID FROm LookupUsers WHERE LookupID = @TickeTypeID) OR @TickeTypeID IS NULL)
GROUP BY CI.UserID FOR XML PATH('')),1,1,'')


INSERT INTO EventLog(LogTime, Event,Descr)
SELECT
GETDATE(),
'[SP_SnifferAutoAllocateTicket]',
'USER : ' + CAST(@USerID as Varchar(10)) + ' was assigned to ticket : ' + CAST(@TicketID as VARCHAR(10)) + ''

INSERT INTO EventLog(LogTime, Event,Descr)
SELECT
GETDATE(),
'[SP_SnifferAutoAllocateTicket]',
'-------------------------------------------------------------------------------------'


SET NOCOUNT OFF
GO