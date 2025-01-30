SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Create_NightBridge_Lead_Enquiry] (@Company VARCHAR(100), @FirstName VARCHAR(100), @Surname VARCHAR(100),
										@Email VARCHAR(100), @Tel VARCHAR(100), @Notes VARCHAR(500), @IsAllDiv INT,
										@Converted INT, @InActive INT, @Subject VARCHAR(200), @LeadStatusValue VARCHAR(50), @LeadFromValue VARCHAR(50),
										@Address1 VARCHAR(100)= NULL,@Address2 VARCHAR(100)= NULL,@Area VARCHAR(100)= NULL,@Province VARCHAR(100)= NULL,
										@Code VARCHAR(100)= NULL,@Country VARCHAR(100)= NULL, @SendEmail bit,@Website VARCHAR(100)= NULL,@Multiselect1ID int= NULL,
										@CustomFieldModule int= NULL,@CustomFieldID int= NULL, @CustomFieldValue VARCHAR(100)= NULL,@CustomForm int= NULL)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2019/03/18
Last modified by  :     Mubin Saiyed
Last modified     :     2019/12/04

***************************************************************************/
BEGIN
	DECLARE @date DATETIME = SYSDATETIME()
	DECLARE @flag BIT = 0
	DECLARE @DivisionID INT = 0;
	DECLARE @lead_id INT=0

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
			IF (ISNULL(@entity_id,0) = 0)
			BEGIN
				INSERT INTO Entity(Company, InActive, DateAdded, DateModified,website) 
					VALUES (@Company, @InActive, @date, @date,@Website) 

				SET @entity_id = SCOPE_IDENTITY()
			END

			--Add/Edit Contact
			DECLARE @entity_contact_id INT = (select Top 1 EntityContactID from EntityContact where EntityID=@entity_id and FirstName=@FirstName and Surname=@Surname)
			IF ISNULL(@entity_contact_id, 0) = 0 
			BEGIN
				INSERT INTO EntityContact(EntityID, FirstName, Surname, Phone1, Email, InActive, DateAdded, DateModified,SendEmail)
				VALUES (@entity_id, @FirstName, @Surname, @Tel, @Email, @InActive, @date, @date,@SendEmail)
				set @entity_contact_id = SCOPE_IDENTITY()
			END
			ELSE
			BEGIN
				UPDATE EntityContact SET Phone1=@Tel,Email=@Email,DateModified=@date where EntityContactID=@entity_contact_id
			END

			--Add Multiselect1 if not exists
			DECLARE @entity_multiselect_id INT = (select Top 1 CRMMultiSelectID from CRMEntityMultiselect where EntityID=@entity_id and MultiselectID=@Multiselect1ID)
			IF ISNULL(@entity_multiselect_id, 0) = 0 AND ISNULL(@Multiselect1ID,0)!=0
			BEGIN
				INSERT INTO CRMEntityMultiselect(EntityID, MultiselectID, Type)
				VALUES (@entity_id,@Multiselect1ID,1)
			END

			--Add Lead Details 
			INSERT INTO LeadDetails(EntityID, EntityContactID, DivisionID, Converted, DateCreated, LeadFromID, StatusID)
				VALUES (@entity_id, @entity_contact_id, @DivisionID, @Converted, @date, @LeadFromID, @LeadStatusID)

			set @lead_id = SCOPE_IDENTITY()

			--Add Lead Notes
			INSERT INTO Notes(EntityID, EntityContactID, DivID, Date, Subject, Description, LeadID)
				VALUES (@entity_id, @entity_contact_id, @DivisionID, @date, @Subject, @Notes, @lead_id)

			--Add Entity Division  if not exists
			DECLARE @entity_div_id INT = (select Top 1 EntityDivisionID from EntityDivision where EntityID=@entity_id and DivisionID=@DivisionID)
			IF ISNULL(@entity_div_id, 0) = 0 AND ISNULL(@DivisionID,0)!=0
			BEGIN
				INSERT INTO EntityDivision(EntityID, DivisionID)
					VALUES (@entity_id, @DivisionID) 
			END

			--Add Entity Contact Division if not exists
			DECLARE @entity_contdiv_id INT = (select Top 1 ContactDivisionID from EntityContactDivision where EntitycontactID=@entity_contact_id and DivisionID=@DivisionID)
			IF ISNULL(@entity_contdiv_id, 0) = 0 AND ISNULL(@DivisionID,0)!=0
			BEGIN
				INSERT INTO EntityContactDivision(EntityContactID, DivisionID)
					VALUES (@entity_contact_id, @DivisionID);
			END
			IF isnull(@Address1,'')!='' OR isnull(@Address2,'')!='' OR isnull(@Area,'')!='' OR isnull(@Province,'')!=''
				OR isnull(@Code,'')!='' OR isnull(@Country,'')!=''
			BEGIN
				INSERT INTO EntityAddress(AddressType,EntityID, Address1,Address2,City,Region,Code,Country)
					VALUES ('Physical',@entity_id, @Address1,@Address2,@Area,@Province,@Code,@Country);
			END

			--Add UDF  if not exists
			IF(isnull(@CustomFieldID,0)!=0 AND isnull(@CustomFieldValue,'')!='')
			BEGIN
				DECLARE @customfieldvalue_id INT = (select Top 1 CustomFieldValueID from CustomFieldValues 
													where EntityID=@entity_id and CustomFieldID=@CustomFieldID
													and CapturedType=@CustomFieldModule)
				IF ISNULL(@customfieldvalue_id, 0) = 0 AND ISNULL(@CustomFieldID,0)!=0
				BEGIN
					INSERT INTO CustomFieldValues(EntityID, CustomFieldID,CustomForm,Value,CapturedType)
						VALUES (@entity_id, @CustomFieldID,@CustomForm,@CustomFieldValue,@CustomFieldModule) 
				END
				ELSE
				BEGIN
					UPDATE CustomFieldValues SET Value=@CustomFieldValue where CustomFieldValueID=@customfieldvalue_id
				END
			END
		END
		select @lead_id
END




GO