SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Create_VisionYachts_Lead_Enquiry] (@Company VARCHAR(100), @FirstName VARCHAR(100), @Surname VARCHAR(100),
										@Email VARCHAR(100), @Tel VARCHAR(100), @ProductTypes VARCHAR(100), @Notes VARCHAR(500), @IsAllDiv INT,
										@Converted INT, @InActive INT, @Subject VARCHAR(200), @LeadStatusValue VARCHAR(50), @LeadFromValue VARCHAR(50),
										@Address1 VARCHAR(100),@Address2 VARCHAR(100),@Area VARCHAR(100),@Province VARCHAR(100),@Code VARCHAR(100)
										,@Country VARCHAR(100))
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2025
/10/28
Last modified by  :    
Last modified     :     

***************************************************************************/
BEGIN
	DECLARE @date DATETIME = SYSDATETIME()
	DECLARE @flag BIT = 0
	DECLARE @DivisionID INT = 0;
	DECLARE @lead_id INT=0
	DECLARE @JohanUserID INT = 119;
	DECLARE @EmailTemplateID INT = 1382;

	IF EXISTS (SELECT * FROM Lookup WHERE IsAllDiv = 1 AND Class = 'divisions')
	BEGIN
		SET @DivisionID = (SELECT TOP 1 LookupID FROM Lookup WHERE IsAllDiv = @IsAllDiv AND Class = 'divisions')
	END
	ELSE
	BEGIN
		SET @DivisionID = (SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'divisions')
	END

	DECLARE @LeadStatusID INT = (SELECT LookupID From Lookup WHERE Value = @LeadStatusValue AND Class = 'Leadstatus')
	IF @LeadStatusID IS NULL
      SET @LeadStatusID = 0
	DECLARE @LeadFromID INT = (SELECT LookupID From Lookup WHERE Value = @LeadFromValue AND Class = 'LeadFrom')
	IF @LeadFromID IS NULL
      SET @LeadFromID = 0

	IF ISNULL(@DivisionID, 0) = 0 
		BEGIN 
			SET @flag = 1
		END

	ELSE IF ISNULL(@LeadStatusID, 0) = 0 AND @flag = 0
		BEGIN 
			SET @flag = 1
		END

	ELSE IF ISNULL(@LeadFromID, 0) = 0 AND @flag = 0
		BEGIN
			SET @flag = 1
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
		 BEGIN TRANSACTION
		 BEGIN TRY
			IF (ISNULL(@entity_id,0) = 0)
			BEGIN
				INSERT INTO Entity(Company, InActive, DateAdded, DateModified) 
					VALUES (@Company, @InActive, @date, @date) 

				SET @entity_id = SCOPE_IDENTITY()
			END
			DECLARE @entity_contact_id INT = (SELECT TOP 1 EntityContactID 
											   FROM EntityContact 
											   WHERE EntityID = @entity_id 
											   AND FirstName = @FirstName 
											   AND Surname = @Surname)
			IF ISNULL(@entity_contact_id, 0) = 0 
			BEGIN
				INSERT INTO EntityContact(EntityID, FirstName, Surname, Phone1, Email, InActive, DateAdded, DateModified)
				VALUES (@entity_id, @FirstName, @Surname, @Tel, @Email, @InActive, @date, @date)
				set @entity_contact_id = SCOPE_IDENTITY()
			END
			ELSE
			BEGIN
				 UPDATE EntityContact SET Phone1=@Tel,Email=@Email,DateModified=@date WHERE EntityContactID=@entity_contact_id AND EntityID=@entity_id
			END

			INSERT INTO LeadDetails(EntityID, EntityContactID, DivisionID, Converted, DateCreated, LeadFromID, StatusID,ProductTypes)
				VALUES (@entity_id, @entity_contact_id, @DivisionID, @Converted, @date, @LeadFromID, @LeadStatusID,@ProductTypes)

			set @lead_id = SCOPE_IDENTITY()

			INSERT INTO dbo.LeadStatusLog (EntityID, StatusID, LeadID, [Date], UserID)
			VALUES (@entity_id, @LeadStatusID, @lead_id, @date, @JohanUserID);

			DECLARE @TemplateSubject VARCHAR(8000), @TemplateBody NVARCHAR(MAX), @FinalSubject VARCHAR(8000),
			@FinalBody NVARCHAR(MAX), @SendTo VARCHAR(4000), @SentFrom VARCHAR(4000), @ContactName VARCHAR(201);

			SET @SendTo = 'johan@visionyachts.com; james@visionyachts.com';
			SET @SentFrom = '<Vision Yachts SA (Pty) Ltd><visionyachtssaptyltd@fusionsoftware.cloud>'; -- should I remove this?

			SELECT @TemplateSubject = Subject, @TemplateBody = Data
			FROM dbo.DocumentTemplate WHERE ID = @EmailTemplateID;

			IF ISNULL(@TemplateBody, '') <> ''
			BEGIN
				SET @FinalSubject = ISNULL(@TemplateSubject, 'New Website Lead');
				SET @FinalBody = @TemplateBody;
				SET @ContactName = LTRIM(RTRIM(CONCAT(ISNULL(@FirstName,''), ' ', ISNULL(@Surname,''))));


				SET @FinalBody = REPLACE(@FinalBody, '{Company Name}', ISNULL(@Company,''));
				SET @FinalBody = REPLACE(@FinalBody, '{Contact name}', @ContactName);
				SET @FinalBody = REPLACE(@FinalBody, '{Email}', ISNULL(@Email,''));
				SET @FinalBody = REPLACE(@FinalBody, '{Cell no}', ISNULL(@Tel,''));
				SET @FinalBody = REPLACE(@FinalBody, '{Lead From}', ISNULL(@LeadFromValue,''));
				SET @FinalBody = REPLACE(@FinalBody, '{Status}', ISNULL(@LeadStatusValue,''));
				SET @FinalBody = REPLACE(@FinalBody, '{DateCreated}', CONVERT(VARCHAR(19), @date, 120));
				SET @FinalBody = REPLACE(@FinalBody, '{ProductTypesOfInterest}', ISNULL(@ProductTypes,''));
				SET @FinalBody = REPLACE(@FinalBody, '{Notes}', ISNULL(@Notes,''));

				SET @FinalBody = REPLACE(@FinalBody, '{Address}',
					LTRIM(RTRIM(
						ISNULL(@Address1,'') +
						CASE WHEN ISNULL(@Address2,'') <> '' THEN ', ' + @Address2 ELSE '' END +
						CASE WHEN ISNULL(@Area,'') <> '' THEN ', ' + @Area ELSE '' END +
						CASE WHEN ISNULL(@Province,'') <> '' THEN ', ' + @Province ELSE '' END +
						CASE WHEN ISNULL(@Code,'') <> '' THEN ', ' + @Code ELSE '' END +
						CASE WHEN ISNULL(@Country,'') <> '' THEN ', ' + @Country ELSE '' END
					))
				);
				DECLARE @DivisionValue VARCHAR(200);
				SELECT @DivisionValue = Value FROM dbo.Lookup WHERE LookupID = @DivisionID;

				SET @FinalBody = REPLACE(@FinalBody, '{Division}', ISNULL(@DivisionValue,''));



				INSERT INTO dbo.Messaging (SendEmail, SendSMS, SendTo, SentFrom, MessageSubject, MessageBody, SendViaService, DateCreated)
				VALUES (1, 0, @SendTo, @SentFrom, @FinalSubject, @FinalBody, 1, SYSDATETIME());
			END

			INSERT INTO Notes(EntityID, EntityContactID, DivID, Date, Subject, Description, LeadID)
				VALUES (@entity_id, @entity_contact_id, @DivisionID, @date, @Subject, @Notes, @lead_id)

			INSERT INTO EntityDivision(EntityID, DivisionID)
				VALUES (@entity_id, @DivisionID) 
	
			INSERT INTO EntityContactDivision(EntityContactID, DivisionID)
				VALUES (@entity_contact_id, @DivisionID);

			IF isnull(@Address1,'')!='' OR isnull(@Address2,'')!='' OR isnull(@Area,'')!='' OR isnull(@Province,'')!=''
				OR isnull(@Code,'')!='' OR isnull(@Country,'')!=''
			BEGIN
				INSERT INTO EntityAddress(AddressType,EntityID, Address1,Address2,City,Region,Code,Country)
					VALUES ('Physical',@entity_id, @Address1,@Address2,@Area,@Province,@Code,@Country);
			END
			COMMIT TRANSACTION
			END TRY
			BEGIN CATCH
			ROLLBACK TRANSACTION
			  SELECT ERROR_MESSAGE() AS ErrorMsg
			SET @lead_id = -1  -- Return error code
			END CATCH
		END
		select @lead_id
END
GO