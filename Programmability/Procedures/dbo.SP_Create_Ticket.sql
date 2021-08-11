SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_Create_Ticket] (@EnquiryType VARCHAR(100),@Company VARCHAR(100), @FirstName VARCHAR(100), @Surname VARCHAR(100),
										@Email VARCHAR(100), @CelNo VARCHAR(100), @Notes VARCHAR(500))
AS
/***************************************************************************
Created by        :     Ntombi Sikhosana
Created date      :     2019/03/26
Last modified by  :     Freddy Schlechter
Last modified     :     2019/12/10 09:11

***************************************************************************/


BEGIN
	DECLARE @msg VARCHAR(150) = 'Company:' + @Company + 'Name: ' + @FirstName + ' ' + @Surname + ' Email Address: ' + @Email + ' Contact Number: ' +  @CelNo + ' Details: ' + @Notes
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

	IF @flag = 0
		BEGIN
			IF EXISTS(SELECT * FROM EntityContact WHERE Email = @Email)
				BEGIN
					DECLARE @entity_contact_id INT = (SELECT TOP 1 EntityContactID FROM EntityContact WHERE Email = @Email)

					DECLARE @entity_id INT = (SELECT TOP 1 EntityID FROM EntityContact WHERE Email = @Email)

					INSERT INTO Tickets(TicketType, EntityID, tMessage, tStatus, DateCaptured, DivID)
						VALUES(@EnquiryType, @entity_id, @msg, @tstatus, @date, @DivisionID)

					declare @ticket_id INT = SCOPE_IDENTITY()

					INSERT INTO TicketContacts(EntityContactID, TicketID)
						VALUES(@entity_contact_id, @ticket_id)
				END
			ELSE
				BEGIN
					INSERT INTO Tickets(TicketType ,tMessage, tStatus, DateCaptured, DivID)
						VALUES(@EnquiryType, @msg, @tstatus, @date, @DivisionID)
				END
		END
END
GO