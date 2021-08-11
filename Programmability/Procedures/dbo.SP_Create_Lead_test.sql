SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_Create_Lead_test]
AS
BEGIN
	
	declare @testcompany VARCHAR(100) = 'Fusion'
	declare @testname VARCHAR(100) = 'Johan';
	declare @testsurname VARCHAR(100) = 'Jones'
	declare @testemail VARCHAR(100) = 'johan@gmail.com'
	declare @testTel VARCHAR(100) = '0112563214'
	declare @testNotes VARCHAR(100) = 'Notes'

   -- INSERT INTO Entity(Company) 
   --     VALUES (@Company) 

	--declare @entity_id INT = SCOPE_IDENTITY()

	--INSERT INTO EntityContact(EntityID, FirstName, Surname, Email)
	--	VALUES (@entity_id, @FirstName, @Surname, @Email)

	--declare @entity_contact_id INT = SCOPE_IDENTITY()

	--INSERT INTO LeadDetails(EntityID, EntityContactID, Notes)
	--	VALUES (@entity_id, @entity_contact_id, @Notes)

	--declare @lead_details_id INT = SCOPE_IDENTITY();

	--INSERT INTO EntityDivision(EntityID, DivisionID)
	--	VALUES (@entity_id, @DivisionID) 
	
	--INSERT INTO EntityContactDivision(EntityContactID, DivisionID)
	--	VALUES (@entity_contact_id, @DivisionID);

	    INSERT INTO Entity(Company) 
        VALUES (@testcompany) 

	declare @entity_id INT = SCOPE_IDENTITY()

	INSERT INTO EntityContact(EntityID, FirstName, Surname, Email)
		VALUES (@entity_id, @testname, @testsurname, @testcompany)

	declare @entity_contact_id INT = SCOPE_IDENTITY()

	INSERT INTO LeadDetails(EntityID, EntityContactID, Notes)
		VALUES (@entity_id, @entity_contact_id, @testNotes)

	declare @lead_details_id INT = SCOPE_IDENTITY();

	INSERT INTO EntityDivision(EntityID, DivisionID)
		VALUES (@entity_id, 1) 
	
	INSERT INTO EntityContactDivision(EntityContactID, DivisionID)
		VALUES (@entity_contact_id, 1);

END

EXEC SP_Create_Lead_test
GO