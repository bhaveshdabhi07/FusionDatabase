SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[PopulateTicketUDFields]
AS
BEGIN
	DECLARE @SSQL VARCHAR(8000)
	DECLARE @TableCreate VARCHAR(8000)
	DECLARE @Field VARCHAR(2000)
	DECLARE @Value VARCHAR(2000)
	DECLARE @EntryID INT
	DECLARE @TabFieldList CURSOR
	DECLARE @UDFields CURSOR

	--##############################################################################################

	IF EXISTS (SELECT name FROM sysobjects WHERE name = N'_TicketFields' AND xtype = 'U')
		DROP TABLE _TicketFields

	SET @TableCreate = 'CREATE TABLE _TicketFields ('
	SET @TabFieldList = CURSOR FAST_FORWARD FOR 
		SELECT DISTINCT
			CF.Fieldname 
		FROM CustomFieldValues CFV
		LEFT JOIN CustomFieldForms CFF ON CFF.formID = CFV.CustomForm
		LEFT JOIN CustomFields CF ON CF.CustomFieldID = CFV.CustomFieldID  
		LEFT JOIN Lookup L ON L.LookupID = GroupID  
		LEFT JOIN LinkLookup LL ON LL.LinkedTo = L.LookupID AND LL.LinkLookupID = SubGroupID 
		WHERE CFF.formName = 'frmLogTicketNew'
		ORDER BY CF.Fieldname 
		
	OPEN @TabFieldList
	FETCH NEXT FROM @TabFieldList INTO @Field
	WHILE @@FETCH_STATUS = 0
	BEGIN 
		SET @TableCreate = @TableCreate + '[' + @Field + '] VARCHAR(2000), '
		FETCH NEXT FROM @TabFieldList INTO @Field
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
			EntityID
		FROM CustomFieldValues CFV
		LEFT JOIN CustomFieldForms CFF ON CFF.formID = CFV.CustomForm
		LEFT JOIN CustomFields CF ON CF.CustomFieldID = CFV.CustomFieldID  
		LEFT JOIN Lookup L ON L.LookupID = GroupID  
		LEFT JOIN LinkLookup LL ON LL.LinkedTo = L.LookupID AND LL.LinkLookupID = SubGroupID 
		WHERE CFF.formName = 'frmLogTicketNew'
		ORDER BY CFV.EntityID 
		
	OPEN @UDFields
	FETCH NEXT FROM @UDFields INTO @Field, @Value, @EntryID

	SET @SSQL = ''

	WHILE @@FETCH_STATUS = 0
	BEGIN 
		IF (SELECT COUNT(*) FROM _TicketFields WHERE EntryID = @EntryID) = 0 
		BEGIN 
			SET @SSQL = 'INSERT INTO _TicketFields ([' + @Field + '], EntryID) VALUES (''' + REPLACE(@Value,CHAR(39), CHAR(39)+CHAR(39))  + ''',' + CONVERT(VARCHAR, @EntryID) + ')'
		END 
		ELSE
		BEGIN 
			SET @SSQL = 'UPDATE _TicketFields SET [' + @Field + '] = ''' + REPLACE(@Value,CHAR(39), CHAR(39)+CHAR(39)) + ''' WHERE EntryID = ' +  CONVERT(VARCHAR, @EntryID)
		END
		
		EXECUTE(@SSQL)
		
		FETCH NEXT FROM @UDFields INTO @Field, @Value, @EntryID
	END
	CLOSE @UDFields
	DEALLOCATE @UDFields
END
GO