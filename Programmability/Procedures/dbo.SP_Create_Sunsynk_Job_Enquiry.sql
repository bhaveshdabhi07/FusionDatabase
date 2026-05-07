SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Create_Sunsynk_Job_Enquiry]
(@DateOfEntry datetime,
@CreatedBy VARCHAR(100)=null,
@CustomerRef VARCHAR(100)=null,
@ProductTypeID INT,
@InvertedTypeID INT=null,
@WarrantyDocumentID INT=null,
@FaultCode VARCHAR(100)=null,
@FaultDescription VARCHAR(500)=null,
@JobStatusID INT=null,
@InActive INT=null,
@IsAllDiv INT=null,
@FirstName VARCHAR(100), 
@Surname VARCHAR(100),
@Email VARCHAR(100), 
@Phone VARCHAR(100)=null,
@SerialNo VARCHAR(100)=null,
@Single bit=null,
@Split bit=null,
@ThreePhase bit=null,
@NoOfPanels VARCHAR(100)=null,
@NoOfStrings VARCHAR(100)=null,
@BatteryType VARCHAR(100)=null,
@PanelSize VARCHAR(100)=null,
@DatePurchased datetime=null,
@Address1 VARCHAR(100)=null,
@Address2 VARCHAR(100)=null,
@Area VARCHAR(100)=null,
@Province VARCHAR(100)=null,
@Code VARCHAR(100)=null,
@Country VARCHAR(100)=null,
@DocumentFile VARCHAR(500)=null,
@ImageFile VARCHAR(500)=null,
@NoOfBatteries VARCHAR(100)=null,
@InstallerName VARCHAR(100)=null,
@CollectionDatetime VARCHAR(100)=null
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2024/02/15
Last modified by  :     
Last modified     :     

***************************************************************************/
BEGIN
	DECLARE @date DATETIME = SYSDATETIME()
	DECLARE @flag BIT = 0
	DECLARE @DivisionID INT = 0;
	DECLARE @CompanyName VARCHAR(100)=@FirstName+@Surname;

	IF EXISTS (SELECT * FROM Lookup WHERE IsAllDiv = 1 AND Class = 'divisions')
	BEGIN
		SET @DivisionID = (SELECT TOP 1 LookupID FROM Lookup WHERE IsAllDiv = @IsAllDiv AND Class = 'divisions')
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

	--Entity Insert
	declare @entity_id INT = 0
	set @entity_id = (Select Top 1 EntityID From Entity Where Company = @CompanyName and Email=@Email)
	IF (ISNULL(@entity_id,0) = 0)
	BEGIN
		INSERT INTO Entity(Company,LegalName,Switchboard,Email, InActive) 
			VALUES (@CompanyName,@CompanyName,@Phone,@Email, @InActive) 

		SET @entity_id = SCOPE_IDENTITY()
	END
	ELSE
	BEGIN
		UPDATE Entity SET LegalName=@CompanyName,Switchboard=@Phone,Email=@Email,DateModified=@date,InActive=@InActive where EntityID=@entity_id
	END
	--Entity Contact Insert
	DECLARE @entity_contact_id INT = (select Top 1 EntityContactID from EntityContact where FirstName=@FirstName and Surname=@Surname and EntityID=@entity_id)
	IF ISNULL(@entity_contact_id, 0) = 0 
	BEGIN
		INSERT INTO EntityContact(EntityID, FirstName, Surname,Cell, Email, InActive, DateAdded)
			VALUES (@entity_id, @FirstName, @Surname, @Phone, @Email, 'false', @date)
		set @entity_contact_id = SCOPE_IDENTITY()
	END
	ELSE
	BEGIN
		UPDATE EntityContact SET Phone1=@Phone,Cell=@Phone,Email=@Email,DateModified=@date,InActive='false' where EntityContactID=@entity_contact_id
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

	--Job Insert
	INSERT INTO Projects(EntityID,DateAdded,ReleaseDate,Additional1,ProjectName, ProjectTypeID, ProjectSubTypeID,QuoteForID,Additional2, ProjectNotes, isJob, DivID,ProjectStateID,Additional3,ClientPO)
		VALUES (@entity_id,@DateOfEntry,@DateOfEntry,@CreatedBy,@CustomerRef, @ProductTypeID, @InvertedTypeID,@WarrantyDocumentID,@FaultCode,@FaultDescription, 1, @DivisionID,@JobStatusID,@InstallerName,@CollectionDatetime)
	Declare @job_id INT = SCOPE_IDENTITY()
	
	--Job Contact Insert
	INSERT INTO ProjContacts(EntityContactID,ProjectID,IsHold)
		VALUES (@entity_contact_id,@job_id,0)

	--Address
	
	--Entity & Entity Contact Address Insert
	IF isnull(@Address1,'')!='' OR isnull(@Address2,'')!='' OR isnull(@Area,'')!='' OR isnull(@Province,'')!=''
				OR isnull(@Code,'')!='' OR isnull(@Country,'')!=''
	BEGIN
		DECLARE @entity_address_id INT = (select Top 1 EntityAddressID from EntityAddress where AddressType='Physical' and EntityID=@entity_id)
		IF ISNULL(@entity_address_id, 0) = 0 
		BEGIN
			INSERT INTO EntityAddress(AddressType,EntityID, Address1,Address2,City,Region,Code,Country)
				VALUES ('Physical',@entity_id, @Address1,@Address2,@Area,@Province,@Code,@Country);
		END
		ELSE
		BEGIN
			UPDATE EntityAddress SET Address1=@Address1,Address2=@Phone,City=@Email,Region=@date,Code=@Code,Country=@Country 
			where EntityAddressID=@entity_address_id
		END

		DECLARE @entity_contact_address_id INT = (select Top 1 EntityContactAddressID from EntityContactAddress where AddressType='Physical' and EntityContactID=@entity_contact_id)
		IF ISNULL(@entity_contact_address_id, 0) = 0 
		BEGIN
			INSERT INTO EntityContactAddress(AddressType,EntityContactID, Address1,Address2,City,Region,Code,Country)
				VALUES ('Physical',@entity_contact_id, @Address1,@Address2,@Area,@Province,@Code,@Country);
		END
		ELSE
		BEGIN
			UPDATE EntityContactAddress SET Address1=@Address1,Address2=@Phone,City=@Email,Region=@date,Code=@Code,Country=@Country 
			where EntityContactAddressID=@entity_contact_address_id
		END

		DECLARE @job_address_id INT = (select Top 1 JobAddressID from JobAddress where AddressType='Physical' and ProjectID=@job_id)
		IF ISNULL(@job_address_id, 0) = 0 
		BEGIN
			INSERT INTO JobAddress(ProjectID,AddressType,EntityID, Address1,Address2,City,Region,Code,Country,isJobtLocation)
				VALUES (@job_id,'Physical',@entity_id, @Address1,@Address2,@Area,@Province,@Code,@Country,1);
		END
		ELSE
		BEGIN
			UPDATE JobAddress SET Address1=@Address1,Address2=@Phone,City=@Email,Region=@date,Code=@Code,Country=@Country,isJobtLocation=1 
			where ProjectID=@job_address_id
		END
	END

	--Insert in Machine Details
	IF @Single IS NOT NULL OR @Split  IS NOT NULL OR @ThreePhase IS NOT NULL OR isnull(@NoOfPanels,'')!=''
	OR isnull(@NoOfStrings,'')!='' OR isnull(@BatteryType,'')!='' OR isnull(@PanelSize,'')!='' 
	OR @DatePurchased IS NOT NULL or isnull(@SerialNo,'')!=''
	BEGIN
		declare @MachineID INT = 0
		set @MachineID = (Select Top 1 MachineConfigID From MachineDetails Where Serialno = @SerialNo)
		IF (ISNULL(@MachineID,0) = 0)
		BEGIN
			INSERT INTO MachineDetails(EntityID,EntityContactID,Installed,IsLoanUnit,Scrapped,Other1,Other2,Other6,Other3,Instalationdate,Serialno,Framalink,CreatedDate) 
				VALUES (@entity_id,@entity_contact_id,@Single,@Split,@ThreePhase,@NoOfPanels,@NoOfStrings,@BatteryType,@PanelSize,@DatePurchased,@SerialNo,@NoOfBatteries,GETDATE()) 

			SET @MachineID = SCOPE_IDENTITY()
		END
		ELSE
		BEGIN
			UPDATE MachineDetails SET Installed=@Single,IsLoanUnit=@Split,Scrapped=@ThreePhase,
			Other1=@NoOfPanels,Other2=@NoOfStrings,Other6=@BatteryType,
			Other3=@PanelSize,Instalationdate=@DatePurchased,Serialno=@SerialNo,Framalink=@NoOfBatteries,
			EntityID=@entity_id,EntityContactID=@entity_contact_id
			where MachineConfigID=@MachineID
		END

		INSERT INTO JobMachine(JOBID,MachineID,EntityID)
		VALUES(@job_id,@MachineID,@entity_id)
	END
	--IF ISNULL(@DocumentFile, '') != '' AND ISNULL(@job_id, 0) != 0 
	--BEGIN
	--	INSERT INTO EntityDocument(EntityID, EntityContactID, ProjectID,Path)
	--		VALUES (@entity_id, @entity_contact_id, @job_id, '/Uploads/EntityDocument/'+@DocumentFile)
	--END
	SELECT @job_id
END
GO