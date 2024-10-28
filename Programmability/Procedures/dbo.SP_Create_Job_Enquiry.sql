SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Create_Job_Enquiry] (@Company VARCHAR(100), @FirstName VARCHAR(100), @Surname VARCHAR(100),
										@Email VARCHAR(100), @CellNo VARCHAR(100),@JobTypeID INT,@JobSubTypeID INT, 
										@JobStatusID INT,@DocumentFile VARCHAR(500),@JobDescription VARCHAR(500),@IsAllDiv INT, 
										@LeadStatusValue VARCHAR(50),@LeadFromValue VARCHAR(50),@InActive INT)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2019/09/06
Last modified by  :     
Last modified     :     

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
		INSERT INTO Entity(Company,LegalName,Email,Switchboard,comptel, InActive, DateAdded, DateModified) 
			VALUES (@Company,@Company,@Email,@CellNo,@CellNo, @InActive, @date, @date) 

		SET @entity_id = SCOPE_IDENTITY()
	END
	ELSE
	BEGIN
		UPDATE Entity SET Email=@Email,Switchboard=@CellNo,DateModified=@date,InActive='false' where EntityID=@entity_id
	END

	DECLARE @entity_contact_id INT = (select Top 1 EntityContactID from EntityContact where FirstName=@FirstName and Surname=@Surname and EntityID=@entity_id)
	IF ISNULL(@entity_contact_id, 0) = 0 
	BEGIN
		INSERT INTO EntityContact(EntityID, FirstName, Surname, Phone1,Cell, Email, InActive, DateAdded, DateModified)
			VALUES (@entity_id, @FirstName, @Surname, @CellNo,@CellNo, @Email, 'false', @date, @date)
		set @entity_contact_id = SCOPE_IDENTITY()
	END
	ELSE
	BEGIN
		UPDATE EntityContact SET Phone1=@CellNo,Cell=@CellNo,Email=@Email,DateModified=@date,InActive='false' where EntityContactID=@entity_contact_id
	END

	DECLARE @lead_id INT = (select Top 1 LeadID from LeadDetails where EntityContactID=@entity_contact_id)
	IF ISNULL(@lead_id, 0) = 0 
	BEGIN
		INSERT INTO LeadDetails(EntityID, EntityContactID, DivisionID, DateCreated, LeadFromID, StatusID)
			VALUES (@entity_id, @entity_contact_id, @DivisionID, @date, @LeadFromID, @LeadStatusID)
	END

	DECLARE @EntityDivisionID INT = (select Top 1 EntityDivisionID from EntityDivision 
									where EntityID=@entity_id and DivisionID=@DivisionID)
	IF ISNULL(@EntityDivisionID, 0) = 0 
	BEGIN
		INSERT INTO EntityDivision(EntityID, DivisionID)
			VALUES (@entity_id, @DivisionID) 
	END
	
	DECLARE @ContactDivisionID INT = (select Top 1 ContactDivisionID from EntityContactDivision 
									where EntitycontactID=@entity_contact_id and DivisionID=@DivisionID)
	IF ISNULL(@ContactDivisionID, 0) = 0 
	BEGIN
		INSERT INTO EntityContactDivision(EntityContactID, DivisionID)
			VALUES (@entity_contact_id, @DivisionID);
	END

	INSERT INTO Projects(EntityID, EntityContactID, ProjectTypeID, ProjectSubTypeID,ProjectStateID, ProjectNotes, isJob, DivID, DateAdded)
		VALUES (@entity_id, @entity_contact_id, @JobTypeID, @JobSubTypeID,@JobStatusID,@JobDescription, 1, @DivisionID, GetDate())
	Declare @job_id INT = SCOPE_IDENTITY()
	
	IF ISNULL(@DocumentFile, '') != '' AND ISNULL(@job_id, 0) != 0 
	BEGIN
		INSERT INTO EntityDocument(EntityID, EntityContactID, ProjectID,Path)
			VALUES (@entity_id, @entity_contact_id, @job_id, '/Uploads/EntityDocument/'+@DocumentFile)
	END

	SELECT @job_id
END
GO