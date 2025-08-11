SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_Convert_StaffDetail_Staff]
(@StaffDetailID int,
@Password varchar(5000),
@StaffIDs varchar(max),
@DivisionID int = null
)
as
/***************************************************************************
Created by        :     
Created date      :     
Last modified by  :     Bhavesh Dabhi 
Last modified     :     2025/07/24
Comments		  :		corrected formatting
***************************************************************************/
Begin
Declare @StaffID int
Declare @OnboardID int
begin transaction
begin try

	DECLARE @CreateUser varchar(50)
	DECLARE @DefaultUserLevel int
	DECLARE @DefaultDivision int
	DECLARE @OnboardFormName varchar(500)
	DECLARE @StaffFormName varchar(500)
	DECLARE @StaffDefaultStatus varchar(500)
	DECLARE @FieldForUserName varchar(50)
	DECLARE @EnableDivisionUserlevellink varchar(50)

	DECLARE @ConvertInterviewStatus varchar(500)
	DECLARE @ConvertInterviewStatusID int
	DECLARE @ConvertInterviewBoardID int

	set @DefaultDivision = (select DepartmentID from StaffDetails where StaffDetailsID=@StaffDetailID)
	set @DefaultUserLevel = (select UserlevelID from OnboardDivisionUserlevelConfig where DivisionID=@DefaultDivision) 
	IF(@DefaultUserLevel IS NULL AND @DivisionID IS NOT NULL)
	BEGIN
		set @DefaultUserLevel = (select UserlevelID from OnboardDivisionUserlevelConfig where DivisionID=@DivisionID) 
		IF(@DefaultUserLevel IS NOT NULL)
		BEGIN
			set @DefaultDivision = @DivisionID
		END
	END


	set @FieldForUserName = (select TOP 1 SettingValue from SystemSetting where SettingName = 'FIELD_USED_FOR_STAFF_USERNAME')
	set @CreateUser = (select TOP 1 SettingValue from SystemSetting where SettingName = 'CREATE_USER_ON_CONVERT')
	IF(@DefaultUserLevel IS NULL AND @DefaultDivision IS NOT NULL)
	BEGIN
		set @DefaultUserLevel = (select TOP 1 sslc.SettingValue from SystemSetting ss join SystemSettingLookupConfig sslc on ss.Id = sslc.SystemSettingID where ss.SettingName = 'USER_PROFILE_WHEN_CONVERT')
	END
	IF(@DefaultUserLevel IS NULL)
	BEGIN
		set @DefaultUserLevel = (select TOP 1 SettingValue from SystemSetting where SettingName = 'USER_PROFILE_WHEN_CONVERT')
	END
	set @OnboardFormName = (select TOP 1 SettingValue from SystemSetting where SettingName = 'UDF_ONBOARD_FORM_NAME')
	set @StaffFormName = (select TOP 1 SettingValue from SystemSetting where SettingName = 'UDF_STAFF_FORM_NAME')
	set @StaffDefaultStatus = (select TOP 1 SettingValue from SystemSetting where SettingName = 'STAFF_DEFAULT_STATUS')
	set @EnableDivisionUserlevellink = (select TOP 1 SettingValue from SystemSetting where SettingName = 'ENABLE_DIVISION_USERLEVEL_LINKING')

	IF(@EnableDivisionUserlevellink = 'TRUE')
	BEGIN
		set @ConvertInterviewStatus = (select TOP 1 dss.SettingValue from SystemSettingLookupConfig dss 
		join SystemSetting ss on dss.SystemSettingID = ss.Id where ss.SettingName = 'STATUS_FOR_CONVERT' AND dss.LookupID = @DefaultDivision)
	END

	IF(ISNULL(@ConvertInterviewStatus,'') = '')
	BEGIN
		set @ConvertInterviewStatus = (select TOP 1 SettingValue from SystemSetting where SettingName = 'STATUS_FOR_CONVERT')
	END
	set @ConvertInterviewStatusID = (CASE WHEN ISNULL(@ConvertInterviewStatus,'') = '' THEN NULL ELSE Convert(int,@ConvertInterviewStatus) END)
	set @ConvertInterviewBoardID = (select TempID from Lookup where LookupID = @ConvertInterviewStatusID)

	--set @StaffID = (select TOP 1 StaffID from Staff s join StaffDetails sd on s.Firstname = sd.Firstname AND s.Surname = sd.Surname AND 
	--s.IDNum = sd.IDNumber AND s.Email = sd.EmailAddress where sd.StaffDetailsID = @StaffDetailID)

	IF(@StaffIDs = '')
	BEGIN
		--Insert into Staff Details,Bank Details
		Insert into Staff
		(Initials,
		Firstname,
		Surname,
		FullName,
		title,
		Gender,
		IDNum,
		NickName,
		Profile,
		PassportNum,
		WorkPermitNo,
		CountryOfIssue,
		ExpiryDate,
		Citizenship,
		Cell,
		Email,
		PhysicallyDisabled,
		NatureOfDisablity,
		MaritalStatus,
		SpouseName,
		SpouseSurname,
		SpouseTelNo1,
		SpouseTelNo2,
		SpouseCellNo,
		StaffPicture,
		BankID,
		Accountname,
		AccountNum,
		AccountTypeID,
		BranchName,
		BranchCode,
		SwiftCode,
		IBANNumber,
		Ethnicity,
		TrailerExpId,
		HazchemExpId,
		OtherTraining,
		PDPTypeID,
		PDPExpiryDate,
		Tel,
		BusCell,
		Ext,
		BusinessEmail,
		BusinessEmail2,
		TaxRefNo,
		Maidenname,
		StaffDetailID,
		isActive,
		BirthDate,
		StaffNum,
		Departmentid,
		JobDepartment,
		WorkPermitExpiryDate,
		StaffSiloID,
		position,
		OccCat,
		OccLevel,
		HRLocation,
		PaypointID,
		PositionTypeId,
		LeaveProfileID,
		UseLeaveStartDate,
		LeaveStartDate,
		CycleStart,
		LeaveOBDate,
		ispermanent,
		IsContractor,
		isContract,
		isOther,
		EmploymentTypeID,
		DateEmployed,
		VisaTypeID,
		BloodTypeID,
		InternationalID,
		TaxFromDate,
		WageTaxID,
		FathersName,
		ProvidentFundNumber,
		PanNumber,
		IsSexualOffender,
		MedicalAdditional1,
		MedicalAdditional2,
		CosttoCompany,
		PayRate,
		BillingRate,
		Additional1,
		Additional2,
		Additional3,
		Additional4,
		Additional5,
		Additional6,
		Additional7,
		Additional8,
		Additional9,
		Additional10,
		Additional11,
		Additional12,
		ForeignNationalID,
		FunctionalDisciplineID,
		SupplierID,
		ProjectReportCategoryID,
		JobDiscr,
		PrefferedLanguage1,
		TaxOffice,
		NoOfChildren,
		CriminalRecord)
		select 
		s.Intials,
		s.Firstname,
		s.Surname,
		isnull(s.Firstname,'')+' '+ISNULL(s.Surname,''),
		s.TitleID,
		s.GenderID,
		s.IDNumber,
		s.NickName,
		s.Profile,
		s.PassportNo,
		s.WorkPermitNo,
		s.IssuedCountryID,
		s.ExpiryDate,
		s.CitizenshipID,
		s.TelNumber1,
		s.EmailAddress,
		s.Disability,
		s.NatureOfDisablility,
		s.MaritialStatusId,
		s.SpouseRelativeFirstName,
		s.SpouseRelativeSurname,
		s.SpouseRelativeTelNo1,
		s.SpouseRelativeTelNo2,
		s.SpouseRelativeCellNo,
		s.StaffPicture,
		sb.BankID,
		sb.AccountHolderName,
		sb.AccountNumber,
		sb.AccountTypeID,
		sb.Branch,
		sb.BrandCode,
		sb.SwiftCode,
		sb.IBANNumber,
		s.RaceID,
		od.TrailerExpId,
		od.HazchemExpId,
		od.OtherTraining,
		od.PDPTypeID,
		od.PDPExpiryDate,
		s.TelNumber2,
		s.TelNumber3,
		s.TelNumber4,
		BusinessEmail,
		BusinessEmail2,
		SARSTaxNo,
		Maidenname,
		@StaffDetailID,
		(CASE WHEN @StaffDefaultStatus = 'Active' THEN CAST(1 as bit) ELSE CAST(0 as bit) END),
		s.BirthDate,
		s.StaffNum,
		ISNULL(@DefaultDivision,s.DepartmentID),
		s.JobDepartment,
		s.WorkPermitExpiryDate,
		s.StaffTypeID,
		s.position,
		s.OccCat,
		s.OccLevel,
		s.location,
		s.PaypointID,
		s.PositionTypeId,
		s.LeaveProfileID,
		s.UseLeaveStartDate,
		s.LeaveStartDate,
		s.CycleStart,
		s.LeaveOBDate,
		s.ispermanent,
		s.IsContractor, 
		s.isContract,
		s.isOther,
		s.EmploymentTypeID,
		o.StartDate,
		s.VisaTypeID,
		s.BloodTypeID,
		s.InternationalID,
		od.FromDate,
		od.WageTaxID,
		od.FathersName,
		od.ProvidentFundNumber,
		od.PanNumber,
		s.IsSexualOffender,
		s.MedicalAdditional1,
		s.MedicalAdditional2,
		s.CosttoCompany,
		s.PayRate,
		s.BillingRate,
		s.Additional1,
		s.Additional2,
		s.Additional3,
		s.Additional4,
		s.Additional5,
		s.Additional6,
		s.Additional7,
		s.Additional8,
		s.Additional9,
		s.Additional10,
		s.Additional11,
		s.Additional12,
		s.ForeignNationalID,
		s.FunctionalDisciplineID,
		s.SupplierID,
		s.ProjectReportCategoryID,
		s.JobDiscr,
		s.PrefferedLanguage1,
		od.TaxOffice,
		s.NoOfChildren,
		s.CriminalRecord
		from StaffDetails s
		left join StaffBankDetails sb on s.StaffDetailsID=sb.StaffDetailID
		left join OtherDetails od on s.StaffDetailsID=od.StaffDetailId
		left join Onboarding o on s.StaffDetailsID = o.StaffDetailID
		left join OnboardJobDeparment ojd on o.DepartmentID = ojd.OnboardJobDepID
		left join Projects p on ojd.ProjectID = p.ProjectID
		where s.StaffDetailsID=@StaffDetailID

		set @StaffID=SCOPE_IDENTITY()

		update Notes
		set StaffID = @StaffID
		where StaffDetailID = @StaffDetailID

		update JobChecklist
		set StaffID = @StaffID
		where StaffDetailID = @StaffDetailID

	END
	ELSE
	BEGIN
		DECLARE @Initials as varchar(50)
		DECLARE @Firstname as varchar(50)
		DECLARE @Surname as varchar(50)
		DECLARE @FullName as varchar(50)
		DECLARE @NickName as varchar(50)
		DECLARE @Profile as nvarchar(max)
		DECLARE @title as varchar(50)
		DECLARE @Gender as int
		DECLARE @IDNum as varchar(50)
		DECLARE @StaffNum as varchar(50)
		DECLARE @PassportNum as varchar(50)
		DECLARE @WorkPermitNo as varchar(50)
		DECLARE @CountryOfIssue as int
		DECLARE @ExpiryDate as datetime
		DECLARE @BirthDate as datetime
		DECLARE @Citizenship as int
		DECLARE @Cell as varchar(50)
		DECLARE @Tel as varchar(50)
		DECLARE @Email as varchar(50)
		DECLARE @PhysicallyDisabled as int
		DECLARE @NatureOfDisablity as varchar(50)
		DECLARE @MaritalStatus as int
		DECLARE @SpouseName as varchar(50)
		DECLARE @SpouseSurname as varchar(50)
		DECLARE @SpouseTelNo1 as varchar(50)
		DECLARE @SpouseTelNo2 as varchar(50)
		DECLARE @SpouseCellNo as varchar(50)
		DECLARE @StaffPicture as varchar(500)
		DECLARE @BankID as int
		DECLARE @Accountname as varchar(500)
		DECLARE @AccountNum as varchar(50)
		DECLARE @AccountTypeID as int
		DECLARE @BranchName as varchar(50)
		DECLARE @BranchCode as varchar(50)
		DECLARE @Ethnicity as int
		DECLARE @TrailerExpId as int
		DECLARE @HazchemExpId as int
		DECLARE @OtherTraining as varchar(5000)
		DECLARE @PDPTypeID as int
		DECLARE @PDPExpiryDate as datetime
		DECLARE @BusCell as varchar(50)
		DECLARE @Ext as varchar(50)
		DECLARE @BusinessEmail as varchar(50)
		DECLARE @BusinessEmail2 as varchar(50)
		DECLARE @TaxRefNo as varchar(50)
		DECLARE @Maidenname as varchar(500)
		DECLARE @StaffDetailID1 as int
		DECLARE @DepartmentID as int
		DECLARE @BusinessUnitID as int
		DECLARE @WorkPermitExpiryDate as datetime
		DECLARE @StaffTypeID as int
		DECLARE @position as int
		DECLARE @OccCat as int
		DECLARE @OccLevel as int
		DECLARE @location as int
		DECLARE @PaypointID as int
		DECLARE @PositionTypeId as int
		DECLARE @LeaveProfileID as int
		DECLARE @LeaveStartDate as datetime
		DECLARE @CycleStart as datetime
		DECLARE @LeaveOBDate as datetime
		DECLARE @ispermanent as bit
		DECLARE @isContract as bit
		DECLARE @isOther as bit
		DECLARE @UseLeaveStartDate as bit
		DECLARE @EmploymentTypeID as int
		DECLARE @DateEmployed as datetime
		DECLARE @VisaTypeID as int
		DECLARE @BloodTypeID as int
		DECLARE @InternationalID as varchar(50)
		DECLARE @FromDate as datetime
		DECLARE @WageTaxID as int
		DECLARE @FathersName as varchar(100)
		DECLARE @ProvidentFundNumber as varchar(50)
		DECLARE @PanNumber as varchar(50)
		DECLARE @IsSexualOffender as bit
		DECLARE @MedicalAdditional1 as varchar(50)
		DECLARE @MedicalAdditional2 as int
		DECLARE @CosttoCompany as float
		DECLARE @PayRate as money
		DECLARE @BillingRate as float
		DECLARE @Additional1 as varchar(500)
		DECLARE @Additional2 as varchar(500)
		DECLARE @Additional3 as varchar(500)
		DECLARE @Additional4 as varchar(500)
		DECLARE @Additional5 as int
		DECLARE @Additional6 as int
		DECLARE @Additional7 as varchar(500)
		DECLARE @Additional8 as varchar(500)
		DECLARE @Additional9 as int
		DECLARE @Additional10 as int
		DECLARE @Additional11 as int
		DECLARE @Additional12 as int
		DECLARE @ForeignNationalID as int
		DECLARE @FunctionalDisciplineID as int
		DECLARE @SupplierID as int
		DECLARE @ProjectReportCategoryID as int
		DECLARE @JobDiscr as varchar(500)
		DECLARE @PreferredLanguageID1 as int
		DECLARE @TaxOffice as varchar(500)
		DECLARE @NoOfChildren as varchar(500)
		DECLARE @CriminalRecord as int

		select 
		@Initials=s.Intials,
		@Firstname = s.Firstname,
		@Surname = s.Surname,
		@FullName = isnull(s.Firstname,'')+' '+ISNULL(s.Surname,''),
		@title = s.TitleID,
		@Gender = s.GenderID,
		@IDNum = s.IDNumber,
		@StaffNum = s.StaffNum,
		@PassportNum = s.PassportNo,
		@WorkPermitNo = s.WorkPermitNo,
		@CountryOfIssue = s.IssuedCountryID,
		@ExpiryDate = s.ExpiryDate,
		@Citizenship = s.CitizenshipID,
		@Cell = s.TelNumber1,
		@Email = s.EmailAddress,
		@PhysicallyDisabled = s.Disability,
		@NatureOfDisablity = s.NatureOfDisablility,
		@MaritalStatus = s.MaritialStatusId,
		@SpouseName = s.SpouseRelativeFirstName,
		@SpouseSurname = s.SpouseRelativeSurname,
		@SpouseTelNo1 = s.SpouseRelativeTelNo1,
		@SpouseTelNo2 = s.SpouseRelativeTelNo2,
		@SpouseCellNo = s.SpouseRelativeCellNo,
		@StaffPicture = s.StaffPicture,@BankID = sb.BankID,
		@Accountname = sb.AccountHolderName,
		@AccountNum = sb.AccountNumber,
		@AccountTypeID = sb.AccountTypeID,
		@BranchName = sb.Branch,
		@BranchCode = sb.BrandCode,
		@Ethnicity = s.RaceID,
		@TrailerExpId = od.TrailerExpId,
		@HazchemExpId = od.HazchemExpId,
		@OtherTraining = od.OtherTraining,
		@PDPTypeID = od.PDPTypeID,
		@PDPExpiryDate = od.PDPExpiryDate,
		@Tel = s.TelNumber2,
		@BusCell = s.TelNumber3,
		@Ext = s.TelNumber4,
		@BusinessEmail = s.BusinessEmail,
		@BusinessEmail2 = s.BusinessEmail2,
		@TaxRefNo = SARSTaxNo,
		@Maidenname = Maidenname,
		@StaffDetailID1 = @StaffDetailID,
		@BirthDate = BirthDate,
		@DepartmentID = ISNULL(@DefaultDivision,s.DepartmentID),
		@BusinessUnitID = s.JobDepartment,
		@NickName = s.NickName,
		@Profile = s.Profile,
		@WorkPermitExpiryDate=s.WorkPermitExpiryDate,
		@StaffTypeID = s.StaffTypeID,
		@position = s.position,
		@OccCat = s.OccCat,
		@OccLevel = s.OccLevel,
		@location = s.location,
		@PaypointID = s.PaypointID,
		@PositionTypeId = s.PositionTypeId,
		@LeaveProfileID = s.LeaveProfileID,
		@LeaveStartDate = s.LeaveStartDate,
		@CycleStart = s.CycleStart,
		@LeaveOBDate = s.LeaveOBDate,
		@ispermanent = s.ispermanent,
		@isContract = s.isContract,
		@isOther = s.isOther,
		@UseLeaveStartDate = s.UseLeaveStartDate,
		@EmploymentTypeID=s.EmploymentTypeID,
		@DateEmployed = o.StartDate,
		@VisaTypeID = s.VisaTypeID,
		@BloodTypeID = s.BloodTypeID,
		@InternationalID = s.InternationalID,
		@FromDate = od.FromDate,
		@WageTaxID = od.WageTaxID,
		@FathersName = od.FathersName,
		@ProvidentFundNumber = od.ProvidentFundNumber,
		@PanNumber = od.PanNumber,
		@IsSexualOffender=s.IsSexualOffender,
		@MedicalAdditional1=s.MedicalAdditional1,
		@MedicalAdditional2=s.MedicalAdditional2,
		@CosttoCompany=s.CosttoCompany,
		@PayRate=s.PayRate,
		@BillingRate=s.BillingRate,
		@Additional1 = s.Additional1,
		@Additional2 = s.Additional2,
		@Additional3 = s.Additional3,
		@Additional4 = s.Additional4,
		@Additional5 = s.Additional5,
		@Additional6 = s.Additional6,
		@Additional7 = s.Additional7,
		@Additional8 = s.Additional8,
		@Additional9 = s.Additional9,
		@Additional10 = s.Additional10,
		@Additional11 = s.Additional11,
		@Additional12 = s.Additional12,
		@ForeignNationalID = s.ForeignNationalID,
		@FunctionalDisciplineID = s.FunctionalDisciplineID,
		@SupplierID = s.SupplierID,
		@ProjectReportCategoryID = s.ProjectReportCategoryID,
		@JobDiscr = s.JobDiscr,
		@PreferredLanguageID1 = s.PrefferedLanguage1,
		@TaxOffice = od.TaxOffice,
		@NoOfChildren = s.NoOfChildren,
		@CriminalRecord = s.CriminalRecord
		from StaffDetails s
		left join StaffBankDetails sb on s.StaffDetailsID=sb.StaffDetailID
		left join OtherDetails od on s.StaffDetailsID=od.StaffDetailId
		left join Onboarding o on s.StaffDetailsID = o.StaffDetailID
		left join OnboardJobDeparment ojd on o.DepartmentID = ojd.OnboardJobDepID
		left join Projects p on ojd.ProjectID = p.ProjectID
		where s.StaffDetailsID=@StaffDetailID

		update Staff
		set Initials = @Initials,
		Firstname = @Firstname,
		Surname = @Surname,
		FullName = @FullName,
		title = @title,
		Gender = @Gender,
		IDNum = @IDNum,
		PassportNum = 
		@PassportNum,
		WorkPermitNo = @WorkPermitNo,
		CountryOfIssue = @CountryOfIssue,
		ExpiryDate = @ExpiryDate,
		Citizenship = @Citizenship,
		Cell = @Cell,
		Tel = @Tel,
		Email = @Email,
		PhysicallyDisabled = @PhysicallyDisabled,
		StaffNum = @StaffNum,
		NatureOfDisablity = @NatureOfDisablity,
		MaritalStatus = @MaritalStatus,
		SpouseName = @SpouseName,
		SpouseSurname = @SpouseSurname,
		SpouseTelNo1 = @SpouseTelNo1,
		SpouseTelNo2 = @SpouseTelNo2,
		SpouseCellNo = @SpouseCellNo,
		StaffPicture = @StaffPicture,
		BankID = @BankID,
		Accountname = @Accountname,
		AccountNum = @AccountNum,
		Departmentid = @DepartmentID,
		JobDepartment = @BusinessUnitID,
		AccountTypeID = @AccountTypeID,
		BranchName = @BranchName,
		BranchCode = @BranchCode,
		Ethnicity = @Ethnicity,
		TrailerExpId = @TrailerExpId,
		HazchemExpId = @HazchemExpId,
		OtherTraining = @OtherTraining,
		PDPTypeID = @PDPTypeID,
		BirthDate = @BirthDate,
		PDPExpiryDate = @PDPExpiryDate,
		BusCell = @BusCell,
		Ext = @Ext,
		BusinessEmail = @BusinessEmail,
		BusinessEmail2 = @BusinessEmail2,
		TaxRefNo = @TaxRefNo,
		Maidenname = @Maidenname,
		StaffDetailID = @StaffDetailID1,
		NickName = @NickName,
		Profile = @Profile, 
		WorkPermitExpiryDate=@WorkPermitExpiryDate,
		StaffSiloID = @StaffTypeID,
		position = @position,
		OccCat = @OccCat,
		OccLevel = @OccLevel,
		HRLocation= @location,
		PaypointID = @PaypointID,
		PositionTypeId = @PositionTypeId,
		LeaveProfileID = @LeaveProfileID,
		LeaveStartDate = @LeaveStartDate,
		CycleStart = @CycleStart,
		LeaveOBDate = @LeaveOBDate,
		ispermanent = @ispermanent,
		isContract = @isContract,
		isOther = @isOther,
		UseLeaveStartDate = @UseLeaveStartDate,
		EmploymentTypeID=@EmploymentTypeID,
		DateEmployed = @DateEmployed,
		VisaTypeID = @VisaTypeID,
		BloodTypeID = @BloodTypeID,
		InternationalID = @InternationalID,
		TaxFromDate = @FromDate,
		WageTaxID = @WageTaxID,
		FathersName = @FathersName,
		ProvidentFundNumber = @ProvidentFundNumber,
		PanNumber = @PanNumber, 
		IsSexualOffender=@IsSexualOffender, 
		MedicalAdditional1=@MedicalAdditional1,
		MedicalAdditional2=@MedicalAdditional2,
		CosttoCompany =@CosttoCompany,
		PayRate = @PayRate,
		BillingRate = @BillingRate,
		Additional1 = @Additional1,
		Additional2 = @Additional2,
		Additional3 = @Additional3,
		Additional4 = @Additional4,
		Additional5 = @Additional5,
		Additional6 = @Additional6,
		Additional7 = @Additional7,
		Additional8 = @Additional8,
		Additional9 = @Additional9,
		Additional10 = @Additional10,
		Additional11 = @Additional11,
		Additional12 = @Additional12,
		ForeignNationalID = @ForeignNationalID,
		FunctionalDisciplineID = @FunctionalDisciplineID,
		SupplierID = @SupplierID,
		ProjectReportCategoryID = @ProjectReportCategoryID,
		JobDiscr = @JobDiscr,
		PrefferedLanguage1 = @PreferredLanguageID1,
		TaxOffice = @TaxOffice,
		NoOfChildren = @NoOfChildren,
		CriminalRecord = @CriminalRecord
		where CharIndex(',' + convert(varchar,StaffID) +',' ,  ',' + @StaffIDs + ',') > 0

		update Notes
		set StaffID = @StaffID
		where StaffDetailID = @StaffDetailID

		update JobChecklist
		set StaffID = @StaffID
		where StaffDetailID = @StaffDetailID
	END

	IF(@StaffIDs = '')
	BEGIN
		IF(@CreateUser = 'TRUE')
		BEGIN
			DECLARE @UserID as int
			set @UserID = (select TOP 1 UserID from Users where StaffID = @StaffID)

			IF(@UserID IS NULL)
			BEGIN
				--Create User From Staff
				insert into Users(FirstName,Surname,StaffID,DefaultdivisionID,EMail,Username,OnlinePassword,UserlevelID)
				select Firstname,Surname,StaffID,Departmentid,BusinessEmail,
				(CASE WHEN @FieldForUserName = 'First name' THEN Firstname 
				WHEN @FieldForUserName = 'First name and Surname' THEN Firstname + ' ' + Surname
				WHEN @FieldForUserName = 'Staff number' THEN StaffNum
				WHEN @FieldForUserName = 'Staff email' THEN Email
				ELSE Firstname END),
				@Password,@DefaultUserLevel from Staff where StaffID = @StaffID

				set @UserID=SCOPE_IDENTITY()

				insert into UserDivisions(DivisionID,IsDefault,UserID)
				values((select Departmentid from Staff where StaffID = @StaffID),1,@UserID)
			END
			ELSE
			BEGIN
				DECLARE @uFirstName as varchar(50)
				DECLARE @uSurname as varchar(50)
				DECLARE @uStaffID as int
				DECLARE @uDefaultdivisionID as int
				DECLARE @uEMail as varchar(50)
				DECLARE @uUsername as varchar(50)
				DECLARE @uOnlinePassword as varchar(50)
				DECLARE @uUserlevelID as int

				select @uFirstName = Firstname,@uSurname = Surname,@uStaffID = StaffID,@uDefaultdivisionID = Departmentid,
				@uEMail = BusinessEmail,@uUsername = (CASE WHEN @FieldForUserName = 'First name' THEN Firstname 
				WHEN @FieldForUserName = 'First name and Surname' THEN Firstname + ' ' + Surname
				WHEN @FieldForUserName = 'Staff number' THEN Cell
				WHEN @FieldForUserName = 'Staff email' THEN Email
				ELSE Firstname END),@uOnlinePassword = @Password,@uUserlevelID = @DefaultUserLevel from Staff where StaffID = @StaffID

				update Users
				set FirstName = @uFirstName,Surname = @uSurname,StaffID = @uStaffID,DefaultdivisionID = @uDefaultdivisionID,
				EMail = @uEMail,Username = @uUsername,OnlinePassword = @uOnlinePassword,UserlevelID = @uUserlevelID
				where UserID = @UserID

				delete from UserDivisions where DivisionID = @uDefaultdivisionID AND UserID = @UserID

				insert into UserDivisions(DivisionID,IsDefault,UserID)
				values(@uDefaultdivisionID,1,@UserID)
			END
		END

		DECLARE @ReportingTo as int
		set @ReportingTo = (select TOP 1 ReportingTo From Onboarding where StaffDetailID=@StaffDetailID)

		IF(@ReportingTo IS NOT NULL)
		BEGIN
			
			update Staff
			set IsHRDepartment = 1
			where StaffID = @ReportingTo

			update Staff
			set reviewerStaffID = @ReportingTo
			where StaffID = @StaffID

			Insert into ReviewHRReviewer(StaffID,ReviewerID)
			values(@StaffID,@ReportingTo)
		END

		--Insert Staff Permits
		select * from StaffPermits
		Insert into StaffPermits(PermitTypeID,PermitValue,ExpiryDate,StaffID)
		select PermitTypeID,PermitValue,ExpiryDate,@StaffID from StaffPermits 
		where StaffDetailId=@StaffDetailID
		
		--Insert Physical address & Postal Address
		Insert into StaffAddress(AddressType,Address1,Address2,Address3,City,Region,Code,Country,StaffID)
		select AddressType,Address1,Address2,Address3,City,Region,Code,Country,@StaffID from StaffOnboardAddress 
		where StaffDetailId=@StaffDetailID

		--Insert Next Of Kin
		Insert into StaffAddress(AddressType,Address1,Address2,Address3,City,Region,Code,Country,StaffID)
		select 'Next Of Kin Address',Address1,Address2,Address3,City,Province,Code,Country,@StaffID from StaffNextOfKin 
		where StaffDetailsID=@StaffDetailID AND [Type] = 'Next Of Kin 1'

		--Insert Next Of Kin 2
		Insert into StaffAddress(AddressType,Address1,Address2,Address3,City,Region,Code,Country,StaffID)
		select 'Next Of Kin 2 Address',Address1,Address2,Address3,City,Province,Code,Country,@StaffID from StaffNextOfKin 
		where StaffDetailsID=@StaffDetailID AND [Type] = 'Next Of Kin 2'

		---Insert Staff Driving License
		Insert into StaffDriving(LicenseTypeId,DateOfIssue,PlaceOfIssue,DrivingPeriod,LicenseExpiryDate,
		OperatingLicenseType,OperatingLicenseExpiryDate,Document,FileName,StaffID)
		select LicenseTypeId,DateOfIssue,PlaceOfIssue,DrivingPeriod,LicenseExpiryDate,
		OperatingLicenseType,OperatingLicenseExpiryDate,Document,FileName,@StaffID from DrivingLicense
		where StaffDetailsId=@StaffDetailID

		--Insert Staff Document
		Insert into CommonDocument(CommonId,CommonType,LabelName,FileName,Description,DocumentTypeId,DateAdded,AddedBy,IsApproved,DocumentTemplateID)
		select @StaffID,'Staff',LabelName,FileName,Description,DocumentTypeId,DateAdded,@StaffID,IsCorrect,DocumentTemplateID from StaffDoc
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

			--Insert into Staff Job Roles
		Insert into StaffJobRoleMapping(StaffID,JobRoleID)
		select @StaffID,JobRoleID from StaffDetailJobRoleMapping
		where StaffDetailID=@StaffDetailID

		--Update Next Of Kin 1 details

		update stf
		set stf.SName = Nk1.FirstName,stf.SSurname = Nk1.Surname,stf.SCell = Nk1.Cell,stf.sTel = Nk1.Tel,stf.sEmail = Nk1.Email,stf.Relationship = Nk1.Relationship
		from Staff stf
		inner join (select * from StaffNextOfKin where Type = 'Next Of Kin 1') Nk1 on stf.StaffDetailID = Nk1.StaffDetailsID
		where stf.StaffID = @StaffID AND stf.StaffDetailID = @StaffDetailID

		update stf
		set stf.SName2 = Nk2.FirstName,stf.SSurname2 = Nk2.Surname,stf.SCell2 = Nk2.Cell,stf.sTel2 = Nk2.Tel,stf.sEmail2 = Nk2.Email,stf.Relationship2 = Nk2.Relationship
		from Staff stf
		inner join (select * from StaffNextOfKin where Type = 'Next Of Kin 2') Nk2 on stf.StaffDetailID = Nk2.StaffDetailsID
		where stf.StaffID = @StaffID AND stf.StaffDetailID = @StaffDetailID
		
		Insert into StaffAddress(AddressType,Address1,Address2,Address3,City,Region,Code,Country,StaffID)
		select 'Next Of Kin Address',Address1,Address2,Address3,City,Province,Code,Country,@StaffID from StaffNextOfKin 
		where Type = 'Next Of Kin 1' AND StaffDetailsID=@StaffDetailID

		Insert into StaffAddress(AddressType,Address1,Address2,Address3,City,Region,Code,Country,StaffID)
		select 'Next Of Kin 2 Address',Address1,Address2,Address3,City,Province,Code,Country,@StaffID from StaffNextOfKin 
		where Type = 'Next Of Kin 2' AND StaffDetailsID=@StaffDetailID
	END
	--updating IsConverted

	SET @OnboardID = (select TOP 1 OnboardingID From Onboarding where StaffDetailID=@StaffDetailID)
	if(@OnboardID>0)
	Begin
		update Onboarding set IsConverted=1,StatusID = @ConvertInterviewStatusID,InterviewBoardID = @ConvertInterviewBoardID where StaffDetailID=@StaffDetailID
	End
	else
	Begin
		insert into Onboarding(StaffDetailID,IsConverted,StatusID,InterviewBoardID) values(@StaffDetailID,1,@ConvertInterviewStatusID,@ConvertInterviewBoardID)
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
	return 0
end catch
commit transaction
return @StaffID
End
GO