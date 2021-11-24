SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_Convert_StaffDetail_Staff]
(@StaffDetailID int,
@Password varchar(5000))
as
Begin
Declare @StaffID int
Declare @OnboardID int
begin transaction
begin try

	DECLARE @CreateUser varchar(50)
	DECLARE @DefaultUserLevel int
	DECLARE @OnboardFormName varchar(500)
	DECLARE @StaffFormName varchar(500)
	set @CreateUser = (select TOP 1 SettingValue from SystemSetting where SettingName = 'CREATE_USER_ON_CONVERT')
	set @DefaultUserLevel = (select TOP 1 SettingValue from SystemSetting where SettingName = 'USER_PROFILE_WHEN_CONVERT')
	set @OnboardFormName = (select TOP 1 SettingValue from SystemSetting where SettingName = 'UDF_ONBOARD_FORM_NAME')
	set @StaffFormName = (select TOP 1 SettingValue from SystemSetting where SettingName = 'UDF_STAFF_FORM_NAME')

	--Insert into Staff Details,Bank Details
	Insert into Staff(Initials,Firstname,Surname,FullName,title,Gender,IDNum,
	PassportNum,WorkPermitNo,CountryOfIssue,ExpiryDate,Citizenship,Tel,Email,PhysicallyDisabled,
	NatureOfDisablity,MaritalStatus,SpouseName,SpouseSurname,SpouseTelNo1,
	SpouseTelNo2,SpouseCellNo,StaffPicture,BankID,Accountname,AccountNum,
	AccountTypeID,BranchName,BranchCode,Ethnicity,TrailerExpId,HazchemExpId,OtherTraining,PDPTypeID,
	PDPExpiryDate,sTel,sTel2,Ext,TaxRefNo,Maidenname,StaffDetailID)
	select s.Intials,s.Firstname,s.Surname,isnull(s.Firstname,'')+' '+ISNULL(s.Surname,''),s.TitleID,s.GenderID,s.IDNumber,
	s.PassportNo,s.WorkPermitNo,s.IssuedCountryID,s.ExpiryDate,s.CitizenshipID,s.TelNumber1,s.EmailAddress,s.Disability,
	s.NatureOfDisablility,s.MaritialStatusId,s.SpouseRelativeFirstName,s.SpouseRelativeSurname,s.SpouseRelativeTelNo1,
	s.SpouseRelativeTelNo2,s.SpouseRelativeCellNo,s.StaffPicture,sb.BankID,sb.AccountHolderName,sb.AccountNumber,
	sb.AccountTypeID,sb.Branch,sb.BrandCode,s.RaceID,od.TrailerExpId,od.HazchemExpId,od.OtherTraining,od.PDPTypeID,
	od.PDPExpiryDate,s.TelNumber2,s.TelNumber3,s.TelNumber4,SARSTaxNo,Maidenname,@StaffDetailID
	from StaffDetails s
	left join StaffBankDetails sb on s.StaffDetailsID=sb.StaffDetailID
	left join OtherDetails od on s.StaffDetailsID=od.StaffDetailId
	where s.StaffDetailsID=@StaffDetailID

	set @StaffID=SCOPE_IDENTITY()


	IF(@CreateUser = 'TRUE')
	BEGIN
		--Create User From Staff
		insert into Users(FirstName,Surname,StaffID,DefaultdivisionID,EMail,Username,OnlinePassword,UserlevelID)
		select Firstname,Surname,StaffID,Departmentid,Email,Firstname,@Password,@DefaultUserLevel from Staff where StaffID = @StaffID
	END

	--Insert Physical address & Postal Address
	Insert into StaffAddress(AddressType,Address1,Address2,Address3,City,Region,Code,Country,StaffID)
	select AddressType,Address1,Address2,Address3,City,Region,Code,Country,@StaffID from StaffOnboardAddress 
	where StaffDetailId=@StaffDetailID

	---Insert Staff Driving License
	Insert into StaffDriving(LicenseTypeId,DateOfIssue,PlaceOfIssue,DrivingPeriod,LicenseExpiryDate,
	OperatingLicenseType,OperatingLicenseExpiryDate,Document,FileName,StaffID)
	select LicenseTypeId,DateOfIssue,PlaceOfIssue,DrivingPeriod,LicenseExpiryDate,
	OperatingLicenseType,OperatingLicenseExpiryDate,Document,FileName,@StaffID from DrivingLicense
	where StaffDetailsId=@StaffDetailID

	--Insert Staff Document
	Insert into CommonDocument(CommonId,CommonType,LabelName,FileName,Description,DocumentTypeId,DateAdded,AddedBy)
	select @StaffID,'Staff',LabelName,FileName,Description,DocumentTypeId,DateAdded,@StaffID from StaffDoc
	where StaffDetailId=@StaffDetailID

	--Insert into Staff History
	Insert into History(HistoryFrom,HistoryTo,Company,Position,StaffID)
	select HistoryFrom,HistoryTo,Company,Position,@StaffID from StaffHistory
	where StaffDetailId=@StaffDetailID

	--Insert into Staff Reference
	Insert into StaffRef(RefereeName,Company,ContactNo,Designation,CellNo,StaffId)
	select RefereeName,Company,ContactNo,Designation,CellNo,@StaffID from StaffReference
	where StaffDetailId=@StaffDetailID

	--Insert Staff Skills(Key,Business,Qualification)
	Insert into UserSkill(SkillTypeID,Description,InstitutionID,FromDate,ToDate,
	RatingID,QualFilename,CreatedDate,StaffID)
	select SkillTypeID,Description,InstitutionID,FromDate,ToDate,
	RatingID,QualFilename,CreatedDate,@StaffID from StaffSkill
	where StaffDetailID=@StaffDetailID

	--Insert into Staff Vehicle And Trailer Experiance
	Insert into VehicleAndTrailerExp(MakeAndModel,DateFrom,DateTo,Description,StaffID)
	select MakeAndModel,DateFrom,DateTo,Description,@StaffID from StaffVehicleAndTrailerExp
	where StaffDetailsId=@StaffDetailID

		--Insert into Staff Education And Other Skills
	Insert into Education(Type,StartDate,EndDate,Qualification,NameOfInstitutions,StaffID)
	select Type,StartDate,EndDate,Qualification,NameOfInstitutions,@StaffID from StaffEducation
	where StaffDetailsId=@StaffDetailID

	--updating IsConverted

	SET @OnboardID = (select TOP 1 OnboardingID From Onboarding where StaffDetailID=@StaffDetailID)
	if(@OnboardID>0)
	Begin
		update Onboarding set IsConverted=1 where StaffDetailID=@StaffDetailID
	End
	else
	Begin
		insert into Onboarding(StaffDetailID,IsConverted) values(@StaffDetailID,1)
	End

	IF(@OnboardFormName = @StaffFormName)
	BEGIN
		select CustomFieldID,CustomForm,Value into #OnboardUDF from CustomFieldValues where EntityID = @StaffDetailID AND CapturedType = 18

		insert into CustomFieldValues(EntityID,CustomFieldID,CustomForm,Value,CapturedType)
		select @StaffID,CustomFieldID,CustomForm,Value,9 from #OnboardUDF
	END

end try
begin catch
    rollback transaction
	return 1
end catch
commit transaction
return 0
End
GO