SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Create_Ticket_MTN] (@EntityID INT, @FirstName VARCHAR(100), @Surname VARCHAR(100),
										@Email VARCHAR(100), @CelNo VARCHAR(100), @FloorLevel VARCHAR(100),@DeskNumber VARCHAR(100),
										@Subject VARCHAR(100), @Description VARCHAR(500))
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2025/10/13
Last modified by  :     Mubin Saiyed
Last modified     :     2025/10/30

***************************************************************************/


BEGIN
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
		 SELECT 'ERROR! DIVISION NOT FOUND' AS ErrorMessage
		 RETURN
	  END
	 ELSE IF ISNULL(@tstatus, 0) = 0 AND @flag = 0
	  BEGIN 
		  SET @flag = 1
		 SELECT 'ERROR! TSTATUS NOT FOUND.' AS ErrorMessage
		 RETURN
	  END

	DECLARE @entity_contact_id INT = (SELECT TOP 1 EntityContactID FROM EntityContact WHERE Email = @Email and EntityID=@EntityID)

	IF @entity_contact_id is null
	BEGIN
		INSERT INTO EntityContact(EntityID,FirstName,Surname,Email,Phone1,Cell,DateAdded)
			values(@EntityID,@FirstName,@Surname,@Email,@CelNo,@CelNo,getdate())
			SET @entity_contact_id= SCOPE_IDENTITY()
	END
	ELSE
	BEGIN
		UPDATE EntityContact SET Phone1=@CelNo,Cell=@CelNo,DateModified=getdate() where EntityContactID=@entity_contact_id
	END

	INSERT INTO Tickets(EntityID, tStatus, DateCaptured, DivID,AdditionalText1,AdditionalText2,tSubj,tMessage)
		VALUES( @EntityID, @tstatus, @date, @DivisionID,@FloorLevel,@DeskNumber,@Subject,@Description)

	declare @ticket_id INT = SCOPE_IDENTITY()

	INSERT INTO TicketContacts(EntityContactID, TicketID)
		VALUES(@entity_contact_id, @ticket_id)
END
GO