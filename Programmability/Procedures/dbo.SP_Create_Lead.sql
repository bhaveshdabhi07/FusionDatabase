SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Create_Lead] (@Company VARCHAR(100), @FirstName VARCHAR(100), @Surname VARCHAR(100),
										@Email VARCHAR(100), @Tel VARCHAR(100), @Notes VARCHAR(500), @IsAllDiv INT,
										@Converted INT, @InActive INT, @Subject VARCHAR(200), @LeadStatusValue VARCHAR(50), @LeadFromValue VARCHAR(50))
AS
/***************************************************************************
Created by        :     Ntombi Sikhosana
Created date      :     2019/03/18
Last modified by  :     Freddy
Last modified     :     2023/06/22

***************************************************************************/
BEGIN
	DECLARE @date DATETIME = SYSDATETIME()
	DECLARE @flag BIT = 0
	DECLARE @DivisionID INT = 0;

	IF EXISTS (SELECT * FROM Lookup WHERE IsAllDiv = 1 AND Class = 'divisions')
	BEGIN
		SET @DivisionID = (SELECT TOP 1 LookupID FROM Lookup WHERE IsAllDiv = @IsAllDiv AND Class = 'divisions')
	END
	ELSE
	BEGIN
		SET @DivisionID = (SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'divisions')
	END

	DECLARE @LeadStatusID INT = (SELECT LookupID From Lookup WHERE Value = @LeadStatusValue AND Class = 'Leadstatus')
	DECLARE @LeadFromID INT = (SELECT LookupID From Lookup WHERE Value = @LeadFromValue AND Class = 'LeadFrom')

	IF ISNULL(@DivisionID, 0) = 0 
		BEGIN 
			SET @flag = 1
			SELECT 'ERROR! DIVISION NOT FOUND'
		END

	ELSE IF ISNULL(@LeadStatusID, 0) = 0 AND @flag = 0
		BEGIN 
			SET @flag = 1
			SELECT 'ERROR! LEAD STATUS ID NOT FOUND.'
		END

	ELSE IF ISNULL(@LeadFromID, 0) = 0 AND @flag = 0
		BEGIN
			SET @flag = 1
			SELECT 'ERROR! LEAD FROM ID NOT FOUND.'
		END

		declare @entity_id INT = 0
		set @entity_id = (Select Top 1 EntityID From Entity Where Company = @Company)

		IF (ISNULL(@entity_id,0) = 0)
		BEGIN
			SET @entity_id = (Select Top 1 EntityID From EntityContact Where Email = @Email)
		END

		IF (ISNULL(@entity_id,0) = 0)
		BEGIN
			SET @entity_id = (Select Top 1 EntityID From Entity Where Switchboard = @Tel)
		END

		IF (ISNULL(@entity_id,0) = 0)
		BEGIN
			SET @entity_id = (Select Top 1 EntityID From EntityContact Where Phone1 = @Tel OR Cell = @Tel)
		END


	IF @flag = 0
		BEGIN
			IF (ISNULL(@entity_id,0) = 0)
			BEGIN
				INSERT INTO Entity(Company, InActive, DateAdded, DateModified) 
					VALUES (@Company, @InActive, @date, @date) 

				SET @entity_id = SCOPE_IDENTITY()
			END
			INSERT INTO EntityContact(EntityID, FirstName, Surname, Phone1, Email, InActive, DateAdded, DateModified)
				VALUES (@entity_id, @FirstName, @Surname, @Tel, @Email, @InActive, @date, @date)

			declare @entity_contact_id INT = SCOPE_IDENTITY()

			INSERT INTO LeadDetails(EntityID, EntityContactID, DivisionID, Converted, DateCreated, LeadFromID, StatusID)
				VALUES (@entity_id, @entity_contact_id, @DivisionID, @Converted, @date, @LeadFromID, @LeadStatusID)

			declare @lead_id INT = SCOPE_IDENTITY()

			INSERT INTO Notes(EntityID, EntityContactID, DivID, Date, Subject, Description, LeadID)
				VALUES (@entity_id, @entity_contact_id, @DivisionID, @date, @Subject, @Notes, @lead_id)

			INSERT INTO EntityDivision(EntityID, DivisionID)
				VALUES (@entity_id, @DivisionID) 
	
			INSERT INTO EntityContactDivision(EntityContactID, DivisionID)
				VALUES (@entity_contact_id, @DivisionID);
		END
END
GO