SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create procedure [dbo].[SP_Create_Ticket_ADV] (@TicketType VARCHAR(100), @FirstName VARCHAR(100),@Surname VARCHAR(100), @CountryAssign VARCHAR(100),
@Email VARCHAR(100), @Notes VARCHAR(500),@ContactNo varchar(50),@DefaultEntityID int)
AS
/***************************************************************************
Created by        :     Freddy Schlechter
Created date      :     2020/01/21
Last modified by  :   Mubin Saiyed  
Last modified     :     14/07/2020

***************************************************************************/
BEGIN
DECLARE @msg VARCHAR(150) = 'Name: ' + @FirstName+' '+@Surname + ' ContactNo: ' + @ContactNo + ' Email Address: ' + @Email + ' Details: ' + @Notes + ' Country: ' + @CountryAssign
DECLARE @DivisionID INT = 0

DECLARE @tstatus INT = (SELECT TOP 1 LookupID From Lookup WHERE Value LIKE 'New%' and Class = 'ticketstatus')

DECLARE @date DATETIME = SYSDATETIME()
DECLARE @flag BIT = 0

IF EXISTS (SELECT * FROM Lookup WHERE IsAllDiv = 1 AND Class = 'divisions')
BEGIN
SET @DivisionID = (SELECT TOP 1 LookupID FROM Lookup WHERE IsAllDiv = 1 AND Class = 'divisions')
END
ELSE
BEGIN
SET @DivisionID = (SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'divisions')
END

IF ISNULL(@DivisionID, 0) = 0 
BEGIN 
SET @flag = 1
SELECT 'ERROR! DIVISION NOT FOUND'
END

ELSE IF ISNULL(@tstatus, 0) = 0 AND @flag = 0
BEGIN 
SET @flag = 1
SELECT 'ERROR! TSTATUS NOT FOUND.'
END

declare @ticket_id INT 
declare @entity_contact_id INT 
declare @entity_id INT 
IF @flag = 0
BEGIN
IF EXISTS(SELECT Top 1 EntityID,EntityContactID,Email FROM EntityContact WHERE Email = @Email)
	BEGIN
		set @entity_contact_id  = (SELECT TOP 1 EntityContactID FROM EntityContact WHERE Email = @Email)

		set @entity_id = (SELECT EntityID FROM EntityContact WHERE Email = @Email)

		update EntityContact set Phone1=@ContactNo WHERE Email = @Email 

		INSERT INTO Tickets(TicketType, EntityID, tMessage, tStatus, DateCaptured, DivID)
		VALUES(@TicketType, @entity_id, @msg, @tstatus, @date, @DivisionID)

		SET @ticket_id = SCOPE_IDENTITY()

		INSERT INTO TicketContacts(EntityContactID, TicketID)
		VALUES(@entity_contact_id, @ticket_id)
	END
ELSE
	BEGIN
		INSERT INTO EntityContact(EntityID,FirstName,Surname,Email,Phone1)
		values(@DefaultEntityID,@FirstName,@Surname,@Email,@ContactNo)
		SET @entity_contact_id= SCOPE_IDENTITY()

		INSERT INTO Tickets(TicketType ,EntityID,tMessage, tStatus, DateCaptured, DivID)
		VALUES(@TicketType,@DefaultEntityID, @msg, @tstatus, @date, @DivisionID)
		SET @ticket_id = SCOPE_IDENTITY()

		INSERT INTO TicketContacts(EntityContactID, TicketID)
		VALUES(@entity_contact_id, @ticket_id)
	END
END
END
GO