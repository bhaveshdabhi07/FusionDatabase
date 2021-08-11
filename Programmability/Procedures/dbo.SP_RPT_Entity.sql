SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_RPT_Entity]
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

SET @sInsertVC = 'INSERT INTO _EntityFields ([{fieldname}], EntryID) VALUES (' + CHAR(39) + '{value}' + CHAR(39) + ', {entryid})'
SET @sInsertFL = 'INSERT INTO _EntityFields ([{fieldname}], EntryID) VALUES ({value}, {entryid})'
SET @sUpdateVC = 'UPDATE _EntityFields SET [{fieldname}] = ' + CHAR(39) + '{value}' + CHAR(39) + ' WHERE EntryID = {entryid}'
SET @sUpdateFL = 'UPDATE _EntityFields SET [{fieldname}] = {value} WHERE EntryID = {entryid}'

--##############################################################################################

IF EXISTS (SELECT name FROM sysobjects WHERE name = N'_EntityFields' AND xtype = 'U')
	DROP TABLE _EntityFields

SET @TableCreate = 'CREATE TABLE _EntityFields ('
SET @TabFieldList = CURSOR FAST_FORWARD FOR 
	SELECT DISTINCT
		CF.Fieldname ,
		CF.FieldType 
	FROM CustomFieldValues CFV
	LEFT JOIN CustomFieldForms CFF ON CFF.formID = CFV.CustomForm
	LEFT JOIN CustomFields CF ON CF.CustomFieldID = CFV.CustomFieldID  
	LEFT JOIN Lookup L ON L.LookupID = GroupID  
	LEFT JOIN LinkLookup LL ON LL.LinkedTo = L.LookupID AND LL.LinkLookupID = SubGroupID 
	WHERE CFF.formName = 'frmEntityDetails'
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
WHERE CFF.formName = 'frmEntityDetails'
AND EntityID IN (SELECT TicketID FROM Tickets WHERE DateCaptured BETWEEN DATEADD(YEAR, -1, GETDATE()) AND GETDATE())
ORDER BY CFV.EntityID

OPEN @UDFields
FETCH NEXT FROM @UDFields INTO @Field, @Value, @EntryID, @FieldType

SET @SSQL = ''

WHILE @@FETCH_STATUS = 0
BEGIN
	IF (SELECT COUNT(*) FROM _EntityFields WHERE EntryID = @EntryID) = 0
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
    e.EntityID, 
    Company, 
    LegalName,
    [Holding Company],
    sc.SalesConsultant as [SalesConsultant], 
    DateAdded, 
    SwitchBoard, 
    Fax, 
    URL, 
    e.Email, 
    VATNum, 
    VATExemptNum, 
    AcceptsBackOrders, 
    MenthodOfContact, 
    WebSite, 
    NextCallDate, 
    CompRegNum as [Registration Number],
    isnull(u.Firstname,'')+' '+isnull(u.Surname,'') As [Creator],
    [Payment Terms],
    e.modifiedby,
    abc.abcCategory as [ABC],
    Category,
    ODM.AccStatus as [Accounts Status],
    b.Buscat as [BusinessCategory],
    t.type as [Type],
    AccT.AccType,
    e.AccountNum as [Account Number],
    ClientRating,
    ManualRating,
VendorNumber as [Vendor No],
    [Send Accounts To Contact],
    [Send Accounts To Email],
    (SELECT TOP 1 region from EntityAddress Where EntityID = E.EntityID) AS [Province],
    dbo.fnFormatNumber(isnull(e.DebitOrder,0)) as [Debit Order Amt.],
    (SELECT TOP 1 country from EntityAddress Where EntityID = E.EntityID) AS Country,
    (SELECT TOP 1 city from EntityAddress Where EntityID = E.EntityID) AS City,
    TTT.*
from entity e WITH(NOLOCK)
LEFT JOIN (
	SELECT 
		LookupID
		, Value as [Payment Terms] 
	FROM Lookup WITH(NOLOCK)
) lp ON lp.lookupid = E.PaymentTerms
left join (
	select 
		lookupid as typeid
		, value as type 
	from lookup 
	where class like 'type'
) t 
on e.entitytypeid = t.typeid
left join (
	select 
		lookupid as categoryid
		, value as category 
	from lookup WITH(NOLOCK) 
	where class like 'category'
) c 
on e.entitycategoryid = c.categoryid
left join (
	SELECT 
		UserID
		, Firstname
		, Surname
		, Username 
	FROM users WITH(NOLOCK)
) u 
on e.entitycreatorid = u.userid

LEFT JOIN EntityAddress a  WITH(NOLOCK)
ON A.EntityID = E.EntityID 
AND A.EntityAddressID = (SELECT TOP 1 EntityAddressID FROM EntityAddress WHERE EntityID = E.EntityID AND AddressType like 'Phys%')

left join vwnumcontacts nc WITH(NOLOCK) on e.entityid = nc.entityid
left join entitygroup g WITH(NOLOCK) on e.entityid = g.entityid

left join (
	select 
		lookupid as buscatid
		, value as buscat 
	from lookup  WITH(NOLOCK)
	where class like 'buscat'
) b on e.buscatid = b.buscatid
left join (
	select 
		lookupid as abccategoryid
		, value as abccategory 
	from lookup  WITH(NOLOCK)
	where class like 'abc'
) abc on e.abccatid = abc.abccategoryid
left join entitydivision ed WITH(NOLOCK) on ed.entityid = e.entityid
left join (
	select 
		lookupid as AccTypeid
		, value as AccType 
	from lookup WITH(NOLOCK) where class like 'accounttype'
) AccT on e.accounttypeid = AccT.AccTypeid
left join (
	select 
		lookupid as accStatusID
		, value as AccStatus 
	from lookup WITH(NOLOCK) 
	where class like 'accStat'
) ODM on e.AccStatID = ODM.accStatusID
left join( 
	select 
		staffid as SalesConsid
		, ISNULL(FirstName,'') + ' ' + IsNull(Surname,'') As SalesConsultant 
	from staff WITH(NOLOCK)
) SC
on e.salesconsid = SC.SalesConsID

LEFT JOIN (
	SELECT 
		entityID
		, Company as [Holding Company] 
	FROM Entity WITH(NOLOCK)
) HC on e.AlternateCompanyID = HC.Entityid
LEFT JOIN (
	SELECT 
		EntityContactID
		, ISNULL(Firstname,'') + ' ' + ISNULL(Surname,'') as [Send Accounts To Contact]
		, Email as [Send Accounts To Email] 
	FROM EntityContact WITH(NOLOCK)
) ECAcc ON E.InvoiceTo = ECAcc.EntityContactID
LEFT JOIN _EntityFields TTT ON TTT.EntryID = E.EntityID
--WHERE A.DateCaptured BETWEEN DATEADD(YEAR, -1, GETDATE()) AND GETDATE()

--group by e.EntityID, Company, LegalName, DateAdded, SwitchBoard, Fax, URL
--, e.Email, VATNum, VATExemptNum, AcceptsBackOrders, MenthodOfContact
--,WebSite, NextCallDate, CompRegNum,u.Surname,u.Firstname,Category,e.modifiedby
--,abc.abcCategory,b.Buscat,t.type,AccT.AccType,e.accountnum,sc.salesconsultant,
--ClientRating,ManualRating,HC.[Holding Company],[Payment Terms],[Send Accounts To Contact]
--,[Send Accounts To Email],DebitOrder
--,a.country,a.city,a.region,ODM.AccStatus,VendorNumber
--,TTT.*
GO