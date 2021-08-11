SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_RPT_EntityContact]
AS


SET NOCOUNT ON

DECLARE @SSQL VARCHAR(8000)
DECLARE @sInsertVC VARCHAR(8000)
DECLARE @sInsertFL VARCHAR(8000)
DECLARE @sUpdateVC VARCHAR(8000)
DECLARE @sUpdateFL VARCHAR(8000)
DECLARE @TableCreate VARCHAR(8000)
DECLARE @Field VARCHAR(2000)
DECLARE @FieldType VARCHAR(100)
DECLARE @Value VARCHAR(2000)
DECLARE @EntryID INT
DECLARE @TabFieldList CURSOR
DECLARE @UDFields CURSOR

SET @sInsertVC = 'INSERT INTO _EntityContactFields ([{fieldname}], EntryID) VALUES (' + CHAR(39) + '{value}' + CHAR(39) + ', {entryid})'
SET @sInsertFL = 'INSERT INTO _EntityContactFields ([{fieldname}], EntryID) VALUES ({value}, {entryid})'
SET @sUpdateVC = 'UPDATE _EntityContactFields SET [{fieldname}] = ' + CHAR(39) + '{value}' + CHAR(39) + ' WHERE EntryID = {entryid}'
SET @sUpdateFL = 'UPDATE _EntityContactFields SET [{fieldname}] = {value} WHERE EntryID = {entryid}'

--##############################################################################################

IF EXISTS (SELECT name FROM sysobjects WHERE name = N'_EntityContactFields' AND xtype = 'U')
	DROP TABLE _EntityContactFields

SET @TableCreate = 'CREATE TABLE _EntityContactFields ('
SET @TabFieldList = CURSOR FAST_FORWARD FOR 
	SELECT DISTINCT
		CF.Fieldname ,
		CF.FieldType 
	FROM CustomFieldValues CFV
	LEFT JOIN CustomFieldForms CFF ON CFF.formID = CFV.CustomForm
	LEFT JOIN CustomFields CF ON CF.CustomFieldID = CFV.CustomFieldID  
	LEFT JOIN Lookup L ON L.LookupID = GroupID  
	LEFT JOIN LinkLookup LL ON LL.LinkedTo = L.LookupID AND LL.LinkLookupID = SubGroupID 
	WHERE CFF.formName = 'frmContactDetails'
	ORDER BY CF.Fieldname 
	
OPEN @TabFieldList
FETCH NEXT FROM @TabFieldList INTO @Field, @FieldType
WHILE @@FETCH_STATUS = 0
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
	FETCH NEXT FROM @TabFieldList INTO @Field, @FieldType
END

CLOSE @TabFieldList
DEALLOCATE @TabFieldList

SET @TableCreate = @TableCreate + ' EntryID INT)'

EXECUTE(@TableCreate)
--##############################################################################################

SET @UDFields = CURSOR FAST_FORWARD FOR
SELECT
CF.Fieldname,
CFV.Value,
EntityID,
CF.FieldType 
FROM CustomFieldValues CFV
LEFT JOIN CustomFieldForms CFF ON CFF.formID = CFV.CustomForm
LEFT JOIN CustomFields CF ON CF.CustomFieldID = CFV.CustomFieldID  
LEFT JOIN Lookup L ON L.LookupID = GroupID  
LEFT JOIN LinkLookup LL ON LL.LinkedTo = L.LookupID AND LL.LinkLookupID = SubGroupID
WHERE CFF.formName = 'frmContactDetails'
AND EntityID IN (SELECT TicketID FROM Tickets WHERE DateCaptured BETWEEN DATEADD(YEAR, -1, GETDATE()) AND GETDATE())
ORDER BY CFV.EntityID

OPEN @UDFields
FETCH NEXT FROM @UDFields INTO @Field, @Value, @EntryID, @FieldType

SET @SSQL = ''

WHILE @@FETCH_STATUS = 0
BEGIN
	IF (SELECT COUNT(*) FROM _EntityContactFields WHERE EntryID = @EntryID) = 0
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

FETCH NEXT FROM @UDFields INTO @Field, @Value, @EntryID, @FieldType
END

--##############################################################################################

SET NOCOUNT OFF

select 
    ec.EntityContactID,
    SC.SalesConsultant,
    c.Category,
    AccT.AccType,
    D.Division, 
    t.Type as [Type],
    STB.[Sub Type] as [Sub Type], 
    ec.EntityContactID as [Contact ID],
    AlternateContactID, 
    e.Company, 
	EC.JobTitle as [Job Title], 
    ec.Title ,
    ec.Initials, 
    ec.Firstname, 
    ec.Surname, 
    ec.Phone1, 
    ec.Phone2, 
    [Addition 5],
    [Addition 6],
    [Addition 7],
    [Addition 8] ,
    ec.Phone3, 
    ec.HomePhone, 
    ec.Cell, 
    ec.Fax, 
    ec.Email, 
    Birthdate,
    Ext,
    lbdep.Department as [Department],
     lbind.[Industry] as [Industry],
    Spouse,
    AsstTitle,
    AsstName,
    AsstPhone,
    AsstExt,
    eapy.Address1,
    eapy.Address2,
    eapy.Address3,
    eapy.City,
    eapy.State,
    eapy.Code,
    eapy.Region,
    eapy.Country,
    SendEmail,
    SendSMS,
    ec.AccountNum, 
    [Business Category],
    [ABC],
    right('0'+datename(dd,ec.dateadded),2)+'/'+right('0'+cast(datepart(m,ec.dateadded) as nvarchar), 2)+'/'+datename(yyyy,ec.dateadded) as [Created Date], 
    u.username as [Created by],
    EC.Additional1 as [Addition 1],
    EC.Additional2 as [Addition 2],
    EC.Additional3 as [Addition 3],
    EC.Additional4 as [Addition 4], 
    right('0'+datename(dd,ec.datemodified),2)+'/'+right('0'+cast(datepart(m,ec.datemodified) as nvarchar), 2)+'/'+datename(yyyy,ec.datemodified) as [Last Modified Date],
    OutlookID, uu.username as [Modified By],
    (SELECT TOP 1 CONVERT(VARCHAR, CAST(CallDate as DATETIME),103) FROM CallLog WHERE ISNULL(AdvCall,0) = 1 AND EntityContactID = ec.EntityContactID ORDER BY CallDate DESC) as [Last Call],
    (SELECT TOP 1 CONVERT(VARCHAR, CAST([Date] as DATETIME), 103) FROM Appointment a 
    LEFT JOIN AppointmentContacts ac on ac.apptID = a.AppointmentID
    WHERE ac.EntityContactID = ec.EntityContactID ORDER BY [Date] DESC) as [Last Appointment],
    TTT.*
from entitycontact as ec
left join (select lookupid as AccTypeID, value as AccType from lookup where class like 'accounttype') AccT
 on ec.accounttypeid = AccT.AccTypeID
left join (Select lookupid, value from lookup) ls1 on ls1.lookupid = EC.SalesConsID
left join entity e
 on e.entityid = ec.entityid 
left join entitycontactgroup g 
 on ec.entitycontactid = g.entitycontactid 
left join (select lookupid as groupid, value as [Group] from lookup where class like 'group') Gr
 on g.groupid = Gr.groupid 
left join( select staffid as SalesConsid, FirstName + ' ' + IsNull(Surname,'') As SalesConsultant from staff) SC
on ec.salesconsid = SC.SalesConsID
left join (select lookupid as typeid, value as type from lookup where class like 'type') t
 on ec.entitytypeid = t.typeid 
left join (select lookupid as categoryid, value as category from lookup where class like 'category') c
 on ec.entitycategoryid = c.categoryid 
left join (select lookupid as SourceTypeID, value as SourceType from lookup where class like 'Source Type') s
 on ec.ContTypeID = s.SourceTypeID 
left join (select lookupid as InterestID, value as Interest from lookup where class like 'Interest') i
 on ec.InterestID = i.InterestID 
 
left join (select lookupid as ABCID, value as ABC from lookup where class like 'ABC') lABC
 on ec.abccatid = lABC.ABCID  
 
left join (select lookupid as PositionID, value as Position from lookup where class like 'Position') p
 on ec.PositionID = p.PositionID 
left join users u
 on ec.entitycontactcreatorid = u.userid 
left join users uu on ec.EntityContactUpdaterID = uu.userid 
left join entitycontactdivision ed
 on ed.entitycontactid = ec.entitycontactid 
left join (select lookupid as DivisionID, value as Division from lookup where class like 'Divisions') D
 on D.DivisionID = (SELECT TOP 1 DivisionID FROM EntityContactDivision WHERE EntityContactID = EC.EntityContactID)
left join entityaddress eapo
 on eapo.entityaddressid = ec.postaladdrid 
left join entityaddress eapy
 on eapy.entityaddressid = ec.physicaladdrid
left join EntityContactTypes ect
 on ec.entitycontactid = ect.entitycontactid
left join entityContactMOComm ecmc
 on ec.entitycontactid = ecmc.entitycontactid
left join (select lookupid,value as [Business Category] from lookup ) lbcat
on lbcat.lookupid = ec.buscatid
left join (select lookupid,value as [Department] from lookup ) lbdep
on lbdep.lookupid = ec.DepartmentID
left join (select lookupid,value as [Industry] from lookup ) lbind
on lbind.lookupid = ec.IndustryID
left join (select LinkLookupID,value as [Sub Type] from linklookup ) STB
on STB.LinkLookupID = ec.entitysubtypeid
  left join (select lookupid,value as [Addition 5] from lookup ) lbAD1
on lbAD1.lookupid = ec.AdditionalID5
left join (select lookupid,value as [Addition 6] from lookup ) lbAD2
on lbAD2.lookupid = ec.AdditionalID6
left join (select lookupid,value as [Addition 7] from lookup ) lbAD3
on lbAD3.lookupid = ec.AdditionalID7
left join (select lookupid,value as [Addition 8] from lookup ) lbAD4
on lbAD4.lookupid = ec.AdditionalID8
LEFT JOIN _EntityContactFields TTT ON TTT.EntryID = EC.EntityContactID
GO