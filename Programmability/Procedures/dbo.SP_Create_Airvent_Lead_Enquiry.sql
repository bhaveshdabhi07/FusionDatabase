/****** Object:  StoredProcedure [dbo].[SP_Create_Airvent_Lead_Enquiry]    Script Date: 2025/10/13 14:09:03 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
ALTER   PROCEDURE [dbo].[SP_Create_Airvent_Lead_Enquiry] 
(
	@Company VARCHAR(100), 
	@FirstName VARCHAR(100), 
	@Surname VARCHAR(100),							
	@Email VARCHAR(100), 
	@Tel VARCHAR(100), 
	@Notes VARCHAR(500), 
	@IsAllDiv INT,
	@Converted INT, 
	@InActive INT, 
	@Subject VARCHAR(200), 
	@LeadStatusValue VARCHAR(50), 
	@LeadFromValue VARCHAR(50),
	@Address1 VARCHAR(100),
	@Address2 VARCHAR(100),
	@Area VARCHAR(100),
	@Province VARCHAR(100),
	@Code VARCHAR(100),
	@Country VARCHAR(100),
	@EntityTypeID INT,
	@DivisionID INT, 
	@Coordinate varchar(100)
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2025/09/18
Last modified by  :     Jarod Hardouin
Last modified     :     2025/10/13

Added an option for the coordinate to be passed and find a division based on
polygon in AddAggregation table

***************************************************************************/
BEGIN

--DECLARE @Company VARCHAR(100) 
--DECLARE @FirstName VARCHAR(100)
--DECLARE @Surname VARCHAR(100)
--DECLARE @Email VARCHAR(100)
--DECLARE @Tel VARCHAR(100)
--DECLARE @Notes VARCHAR(500)
--DECLARE @IsAllDiv INT
--DECLARE @Converted INT
--DECLARE @InActive INT
--DECLARE @Subject VARCHAR(200)
--DECLARE @LeadStatusValue VARCHAR(50)
--DECLARE @LeadFromValue VARCHAR(50)
--DECLARE @Address1 VARCHAR(100)
--DECLARE @Address2 VARCHAR(100)
--DECLARE @Area VARCHAR(100)
--DECLARE @Province VARCHAR(100)
--DECLARE @Code VARCHAR(100)
--DECLARE @Country VARCHAR(100)
--DECLARE @EntityTypeID INT
--DECLARE @DivisionID INT
--DECLARE @Coordinate VARCHAR(100) = '18.515710232 -34.09517918'



	DECLARE @date DATETIME = SYSDATETIME()
	DECLARE @flag BIT = 0
	DECLARE @lead_id INT=0

	IF @Coordinate IS NOT NULL
	BEGIN
		DECLARE @pIn GEOGRAPHY = GEOGRAPHY::STPointFromText('POINT('+@Coordinate+')', 4326);
		
		SET @DivisionID = 
		(
			SELECT TOP 1 
				lkup.LookupId
			FROM
				Lookup lkup
				LEFT JOIN AddAggregation agr
					ON lkup.Value = agr.FriendlyName
			WHERE agr.GeoLocation.STContains(@pIn) > 0
		)
	END

	IF @DivisionID IS NULL
		BEGIN
		IF EXISTS (SELECT * FROM Lookup WHERE IsAllDiv = 1 AND Class = 'divisions')
		BEGIN
			SET @DivisionID = (SELECT TOP 1 LookupID FROM Lookup WHERE IsAllDiv = @IsAllDiv AND Class = 'divisions')
		END
		ELSE
		BEGIN
			SET @DivisionID = (SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'divisions')
		END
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
				INSERT INTO Entity(Company, InActive, DateAdded, DateModified,EntityTypeID) 
					VALUES (@Company, @InActive, @date, @date,@EntityTypeID) 

				SET @entity_id = SCOPE_IDENTITY()
			END
			DECLARE @entity_contact_id INT = (select Top 1 EntityContactID from EntityContact where FirstName=@FirstName and Surname=@Surname)
			IF ISNULL(@entity_contact_id, 0) = 0 
			BEGIN
				INSERT INTO EntityContact(EntityID, FirstName, Surname, Phone1, Email, InActive, DateAdded, DateModified)
				VALUES (@entity_id, @FirstName, @Surname, @Tel, @Email, @InActive, @date, @date)
				set @entity_contact_id = SCOPE_IDENTITY()
			END
			ELSE
			BEGIN
				UPDATE EntityContact SET Phone1=@Tel,Email=@Email,DateModified=@date where EntityContactID=@entity_contact_id
			END

			INSERT INTO LeadDetails(EntityID, EntityContactID, DivisionID, Converted, DateCreated, LeadFromID, StatusID,EntityTypeID)
				VALUES (@entity_id, @entity_contact_id, @DivisionID, @Converted, @date, @LeadFromID, @LeadStatusID,@EntityTypeID)

			set @lead_id = SCOPE_IDENTITY()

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
		END
	select @lead_id
END