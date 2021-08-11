SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_RPT_Tickets]
AS

SET NOCOUNT ON

DECLARE @SSQL VARCHAR(8000)
DECLARE @sInsertVC VARCHAR(8000)
DECLARE @sInsertFL VARCHAR(8000)
DECLARE @sUpdateVC VARCHAR(8000)
DECLARE @sUpdateFL VARCHAR(8000)
DECLARE @TableCreate VARCHAR(8000)
DECLARE @Field VARCHAR(2000)
DECLARE @LastField VARCHAR(2000)
DECLARE @FieldType VARCHAR(100)
DECLARE @Value VARCHAR(2000)
DECLARE @EntryID INT
DECLARE @TabFieldList CURSOR
DECLARE @UDFields CURSOR

SET @sInsertVC = 'INSERT INTO _TicketFields ([{fieldname}], EntryID) VALUES (' + CHAR(39) + '{value}' + CHAR(39) + ', {entryid})'
SET @sInsertFL = 'INSERT INTO _TicketFields ([{fieldname}], EntryID) VALUES ({value}, {entryid})'
SET @sUpdateVC = 'UPDATE _TicketFields SET [{fieldname}] = ' + CHAR(39) + '{value}' + CHAR(39) + ' WHERE EntryID = {entryid}'
SET @sUpdateFL = 'UPDATE _TicketFields SET [{fieldname}] = {value} WHERE EntryID = {entryid}'
SET @LastField = ''
--##############################################################################################

IF EXISTS (SELECT name FROM sysobjects WHERE name = N'_TicketFields' AND xtype = 'U')
	DROP TABLE _TicketFields

SET @TableCreate = 'CREATE TABLE _TicketFields ('
SET @TabFieldList = CURSOR FAST_FORWARD FOR 
	SELECT DISTINCT
		CF.Fieldname ,
		CF.FieldType 
	FROM CustomFieldValues CFV
	LEFT JOIN CustomFieldForms CFF ON CFF.formID = CFV.CustomForm
	LEFT JOIN CustomFields CF ON CF.CustomFieldID = CFV.CustomFieldID  
	LEFT JOIN Lookup L ON L.LookupID = GroupID  
	LEFT JOIN LinkLookup LL ON LL.LinkedTo = L.LookupID AND LL.LinkLookupID = SubGroupID 
	WHERE CFF.formName = 'frmLogTicketNew'
	AND CF.Fieldname IS NOT NULL
	ORDER BY CF.Fieldname 
	
OPEN @TabFieldList
FETCH NEXT FROM @TabFieldList INTO @Field, @FieldType
WHILE @@FETCH_STATUS = 0
BEGIN 
	IF @LastField <> @Field 
	BEGIN		
		SET @TableCreate = @TableCreate + '[' + @Field + '] '
		IF @FieldType = 'Text'
		BEGIN
			SET @TableCreate = @TableCreate + ' VARCHAR(2000), '
		END
		Else IF @FieldType = 'Numeric'
		BEGIN
			SET @TableCreate = @TableCreate + ' FLOAT, '
		END
		ELSE IF @FieldType = 'Date & Time'
		BEGIN
			SET @TableCreate = @TableCreate + ' DATETIME, '
		END
		ELSE
		BEGIN
			SET @TableCreate = @TableCreate + ' VARCHAR(2000), '
		END		
	END
	SET @LastField  = @Field
	FETCH NEXT FROM @TabFieldList INTO @Field, @FieldType
END

CLOSE @TabFieldList
DEALLOCATE @TabFieldList

SET @TableCreate = @TableCreate + ' EntryID INT)'

EXECUTE(@TableCreate)
--##############################################################################################
SET @LastField = ''
SET @UDFields = CURSOR FAST_FORWARD FOR
SELECT
CF.Fieldname,
CFV.Value,
EntityID,
--CF.FieldType,
CASE CC.DATA_TYPE  
	WHEN 'varchar' THEN 'Text'
	WHEN 'Float' THEN 'Numeric'
	ELSE 'Date & Time'
END
FROM CustomFieldValues CFV
LEFT JOIN CustomFieldForms CFF ON CFF.formID = CFV.CustomForm
LEFT JOIN CustomFields CF ON CF.CustomFieldID = CFV.CustomFieldID  
LEFT JOIN Lookup L ON L.LookupID = GroupID  
LEFT JOIN LinkLookup LL ON LL.LinkedTo = L.LookupID AND LL.LinkLookupID = SubGroupID
LEFT JOIN INFORMATION_SCHEMA.COLUMNS CC ON CC.COLUMN_NAME = CF.Fieldname AND CC.TABLE_NAME = '_TicketFields'
WHERE CFF.formName = 'frmLogTicketNew'
AND EntityID IN (SELECT TicketID FROM Tickets WHERE DateCaptured BETWEEN DATEADD(YEAR, -1, GETDATE()) AND GETDATE())
AND CF.Fieldname IS NOT NULL
ORDER BY CFV.EntityID
OPEN @UDFields
FETCH NEXT FROM @UDFields INTO @Field, @Value, @EntryID, @FieldType

SET @SSQL = ''

WHILE @@FETCH_STATUS = 0
BEGIN
	IF @LastField <> @Field 
	BEGIN
		IF (SELECT COUNT(*) FROM _TicketFields WHERE EntryID = @EntryID) = 0
		BEGIN
			IF @FieldType = 'Numeric'
			BEGIN
				SET @SSQL = @sInsertFL 
			END
			ELSE
			BEGIN
				SET @SSQL = @sInsertVC 
			END
		END
		ELSE
		BEGIN
			IF @FieldType = 'Numeric'
			BEGIN
				SET @SSQL = @sUpdateFL  
			END
			ELSE
			BEGIN
				SET @SSQL = @sUpdateVC
			END
		END

		SET @SSQL = REPLACE(@SSQL, '{fieldname}', @Field)
		
		IF @FieldType = 'Text'
		BEGIN
			SET @SSQL = REPLACE(@SSQL, '{value}', ISNULL(@Value, ''))
		END
		Else IF @FieldType = 'Numeric'
		BEGIN
			SET @SSQL = REPLACE(@SSQL, '{value}', dbo.fn_NullFloatCheck(@Value))
		END
		ELSE IF @FieldType = 'Date & Time'
		BEGIN
			SET @SSQL = REPLACE(@SSQL, '{value}', dbo.fn_NullDateTimeCheck(@Value))
		END
		ELSE
		BEGIN
			SET @SSQL = REPLACE(@SSQL, '{value}', ISNULL(@Value, ''))
		END
			
		SET @SSQL = REPLACE(@SSQL, '{entryid}', @EntryID)
		
		EXECUTE(@SSQL)
	END
	SET @LastField  = @Field
	FETCH NEXT FROM @UDFields INTO @Field, @Value, @EntryID, @FieldType
END

--##############################################################################################

SET NOCOUNT OFF

SELECT
[TicketID],
[Ticket No],
[Date Captured],
[Time Captured],
[Logged By],
[Assigned To],
[Assigned Date and Time],
[Company],
[Call Type],
[Ticket Type],
[Severity],
dbo.fn_GetTicketEscalation([Severity]) as [Severity Escalation],
[Current Status],
[Problem Type],
[Job],
[Client Order Number],
Reference,
Switchboard,
[Fax],
[Send Email],
[Send SMS],
[Machine type],
[Model],
[Division],
[Ticket Duration],
[Dispatch Date/Time],
[Arrival Time],
[Stock Code],
[Serial Number],
[Support Document Added],
YEAR(DateCaptured) as [Year],
DATENAME(MONTH, DateCaptured) as [Month],
[Resolution Type] ,
[Resolution Details], T.* 
FROM (
Select
TicketID,
TicketID AS [Ticket No],
--DateCaptured,
Convert(Varchar,DateCaptured,111) as [Date Captured],
Convert(Varchar,DateCaptured,108) as [Time Captured],
isnull(lb.Firstname,'') + ' ' + isnull(lb.Surname,'') as [Logged By],
isnull(u.Firstname,'') + ' ' + isnull(u.Surname,'') as [Assigned To],
ReminderDateTime As [Assigned Date and Time],
E.Company,
CallType as [Call Type],
TicketType as [Ticket Type],
Severity,tStatus as [Current Status],
ProbType as [Problem Type],
convert(varchar,P.JobNo) + ' : ' + 'ProjectName' as [Job],
T.DivID,
T.UserID,
T.LogByID,
T.DateCaptured,
T.DateCompleted,
T.DispatchDate,
T.ClientPO as [Client Order Number],
Reference,
Switchboard,
E.Fax as [Fax],
AccountNum as [Branch Code],
tMessage as [Problem Details],
Case when isnull(SendEmail,0) = 0 then 'No' else 'Yes' end as [Send Email],
Case when isnull(SendSMS,0) = 0 then 'No' else 'Yes' end as [Send SMS],
LM.Value as [Machine type],
LLM.Value as [Model],
LD.Value as [Division],
DATEDIFF(hour,T.DateCaptured,T.DateCompleted) as [Ticket Duration],
DispatchDate as [Dispatch Date/Time],
ArrivalDate as [Arrival Time],
S.StockCode as [Stock Code],
T.SerialNum as [Serial Number],
Case when SuppDocAdded = 1 then 'Yes' else 'No' end as [Support Document Added],
iSNULL(isComplete,0) as isComplete,
LR.Value as [Resolution Type],
T.tResults as [Resolution Details]
from Tickets T
Left join (SELECT EntityID, Company,Switchboard,Fax,AccountNum FROM Entity) E on E.EntityID = T.EntityID
Left join (SELECT UserID, FirstName ,Surname  FROM Users) lb on lb.UserID = T.LogByID
Left join (SELECT UserID, FirstName, Surname FROM Users) u on u.UserID = T.UserID
Left join (SELECT lookupid, value from lookup where class like 'StockType') LM on T.StockTypeID = LM.LookupID
Left Join (SELECT LinkLookupID, Value from LinkLookup where class like 'StockSubType') LLM on SubStockTypeID = LLM.LinkLookupID
Left join (SELECT lookupid, value from lookup) LD on T.DivID = LD.LookupID
Left join (SELECT StockID, StockCode, StockDescription  FROM AccStock) s on s.StockID = T.StockID
LEFT JOIN (SELECT max(ProjectID) as [JobNo], TicketID as [TickID] FROM Projects GROUP BY TicketID ) P ON T.TicketID = P.TickID
LEFT JOIN (SELECT ProjectName, ProjectID FROM Projects) PN ON P.JobNo = PN.ProjectID
LEFT JOIN (SELECT LookupID, VALUE FROM Lookup) LR ON LR.LookupID = T.ResolutionType
) A
LEFT JOIN _TicketFields T ON T.EntryID = A.TicketID
WHERE A.DateCaptured BETWEEN DATEADD(YEAR, -1, GETDATE()) AND GETDATE()
GO