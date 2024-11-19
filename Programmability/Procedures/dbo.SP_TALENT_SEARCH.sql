SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_TALENT_SEARCH](  
 @Start AS INT,  
 @Length AS INT,  
 @SortBy as int ,  
 @SortOrder as Nvarchar(max),  
 @StaffName as Nvarchar(max) = null,  
 @IDNumber as Nvarchar(max) = null,  
 @GenderList as Nvarchar(max) = null,  
 @ContactDetails as Nvarchar(max) = null,  
 @Suburb as Nvarchar(max) = null,  
 @City as Nvarchar(max) = null,  
 @Country as Nvarchar(max) = null,  
 @RoleID AS INT,  
 @UserID AS INT,  
 @Type AS Nvarchar(max) = null,  
 @EducationDetails as Nvarchar(max) = null,  
 @OtherSkills as Nvarchar(max) = null,  
 @Company as Nvarchar(max) = null,  
 @Position as Nvarchar(max) = null,  
 @FromDate as datetime = null,  
 @ToDate as datetime = null,  
 @ShowBooked as bit = 0,  
 @ShowAvailable bit = 0,
 @PreferredLanguageList as Nvarchar(max) = null,
 @JobRolesList as Nvarchar(max) = null,
 @RaceList as Nvarchar(max) = null,
 @DivisionList as Nvarchar(max) = null, 
 @RegionList as Nvarchar(max) = null  ,
 @StaffNum as Nvarchar(max)= null
 )  
 AS  
 BEGIN  
--Created by : Mubin Saiyed  
--Created date : 2022/03/21  
--Modified by :  hHemednra Vanpariya
--Last modified :  2024/07/04
--Comments    :   Added Type filters
 Declare @HisStaffDetailIDs table  
 (  
  StaffDetailID int  
 )  
  
 IF isnull(@Company,'') != '' or isnull(@Position,'') != ''  
 Begin  
  insert into @HisStaffDetailIDs  
  select StaffDetailId from StaffHistory   
  where (@Company is null or ISNULL(Company,'') like '%'+ @Company + '%')  
  and (@Position is null or ISNULL(Position,'') like '%'+ @Position + '%')  
 End  
  
 Declare @EduStaffDetailIDs table  
 (  
  StaffDetailID int  
 )  
 IF isnull(@EducationDetails,'') != '' or isnull(@OtherSkills,'') != ''  
 Begin  
  insert into @EduStaffDetailIDs  
  select StaffDetailsId from StaffEducation   
  where (@EducationDetails is null or (Type='Education' and ((ISNULL(Qualification,'') like '%'+ @EducationDetails + '%')  
  or (ISNULL(NameOfInstitutions,'') like '%'+ @EducationDetails + '%'))))  
  and (@OtherSkills is null or (Type='OtherSkills' and ((ISNULL(Qualification,'') like '%'+ @OtherSkills + '%')  
  or (ISNULL(NameOfInstitutions,'') like '%'+ @OtherSkills + '%'))))  
 End  
  
 IF isnull(@OtherSkills,'') != ''  
 Begin  
  insert into @EduStaffDetailIDs  
  select StaffDetailID from StaffSkill ss  
  left join Lookup l on ss.SkillTypeID = l.LookupID  
  left join Lookup inst on ss.InstitutionID = inst.LookupID  
  where ISNULL(ss.Description,'') like '%'+ @OtherSkills + '%'  
  OR ISNULL(l.Value,'') like '%'+ @OtherSkills + '%'  
  OR ISNULL(inst.Value,'') like '%'+ @OtherSkills + '%'  
 End  
   
  
 Declare @HisStaffIDs table  
 (  
  StaffID int  
 )  
  
 IF isnull(@Company,'') != '' or isnull(@Position,'') != ''  
 Begin  
  insert into @HisStaffIDs  
  select StaffID from History   
  where (@Company is null or ISNULL(Company,'') like '%'+ @Company + '%')  
  and (@Position is null or ISNULL(Position,'') like '%'+ @Position + '%')  
 End  
  
 Declare @EduStaffIDs table  
 (  
  StaffID int  
 )  
 IF isnull(@EducationDetails,'') != '' or isnull(@OtherSkills,'') != ''  
 Begin  
  insert into @EduStaffIDs  
  select StaffID from Education   
  where (@EducationDetails is null or (Type='Education' and ((ISNULL(Qualification,'') like '%'+ @EducationDetails + '%')  
  or (ISNULL(NameOfInstitutions,'') like '%'+ @EducationDetails + '%'))))  
  and (@OtherSkills is null or (Type='OtherSkills' and ((ISNULL(Qualification,'') like '%'+ @OtherSkills + '%')  
  or (ISNULL(NameOfInstitutions,'') like '%'+ @OtherSkills + '%'))))  
 End  
 IF isnull(@OtherSkills,'') != ''  
 Begin  
  insert into @EduStaffIDs  
  select StaffID from UserSkill us   
  left join Lookup l on us.SkillTypeID = l.LookupID  
  left join Lookup inst on us.InstitutionID = inst.LookupID  
  where ISNULL(us.Description,'') like '%'+ @OtherSkills + '%'  
  OR ISNULL(l.Value,'') like '%'+ @OtherSkills + '%'  
  OR ISNULL(inst.Value,'') like '%'+ @OtherSkills + '%'  
 End  
  
 Declare @BookingStaffIDs table  
 (  
  StaffID int  
 )  
  
 IF (@FromDate IS NOT NULL AND @ToDate IS NOT NULL)  
 Begin  
  insert into @BookingStaffIDs  
  select sbm.StaffID from StaffCalendar sc join StaffBookingMapping sbm on sc.StaffCalendarID = sbm.StaffCalendarID  
  where (CAST(@FromDate as date) <= CAST(StartDate as date) AND CAST(@ToDate as date) >= CAST(StartDate as date))  
  OR (CAST(@FromDate as date) <= CAST(EndDate as date) AND CAST(@ToDate as date) >= CAST(EndDate as date))  
 End  
  
 Declare @StaffCount int  
 Declare @OnboardCount int  
  
 Declare @TalentSearch Table  
 (  
  StaffID int,  
  StaffPicture nvarchar(max),  
  StaffName nvarchar(max),  
  Firstname nvarchar(max),  
  Surname nvarchar(max),  
  Email nvarchar(max),  
  Cell nvarchar(max),  
  Region nvarchar(max),  
  City nvarchar(max),  
  Country nvarchar(max),  
  Type nvarchar(max),  
  IsBooked bit,  
  IsBookingDetails bit,
  Address3 nvarchar(max),
  ForeignNationalName nvarchar(max),
  GenderName nvarchar(max),
  Roles nvarchar(max)
 )  
  
 Insert into @TalentSearch  
 select sf.StaffID,sf.StaffPicture,ISNULL(sf.Firstname,'')+' '+ISNULL(sf.Surname,'') StaffName,sf.Firstname,sf.Surname,  
 sf.Email,sf.Cell,sa.Region,sa.City,sa.Country,'Staff',(CASE WHEN bs.StaffID IS NOT NULL THEN 1 ELSE 0 END),  
 (CASE WHEN (select COUNT(*) from StaffCalendar sc join StaffBookingMapping sbm on sc.StaffCalendarID = sbm.StaffCalendarID where sbm.StaffID = sf.StaffID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END),
 sa.Address3,fn.Value ForeignNationalName,gn.Value GenderName,
 [Roles] = JSON_VALUE(  
       REPLACE(  
        (Select _ = ISNULL(l.Value,'') From StaffJobRoleMapping SJM 
		Left Join Lookup l ON SJM.JobRoleID = l.LookupID Where SJM.StaffID = sf.StaffID FOR JSON PATH)  
        ,'"},{"_":"',', '),'$[0]._')
 from Staff sf  
 left join StaffAddress sa on sf.StaffID= sa.StaffID
 left join Lookup fn on sf.ForeignNationalID= fn.LookupID
 left join Lookup gn on sf.Gender= fn.LookupID
 left join (select DISTINCT StaffID from @BookingStaffIDs) bs on sf.StaffID= bs.StaffID  
 left join (select DISTINCT StaffID from @EduStaffIDs) esf on esf.StaffID=sf.StaffID  
 left join (select DISTINCT StaffID from @HisStaffIDs) hsf on hsf.StaffID=sf.StaffID  
 where sf.isActive=1 and (sa.AddressType='Physical Address' or sa.StaffAddressID is null)  
 and ((@StaffName is null or ISNULL(sf.Firstname,'') like '%'+ @StaffName + '%')  
 or (@StaffName is null or ISNULL(sf.Surname,'') like '%'+ @StaffName + '%')  
 or (@StaffName is null or ISNULL(sf.Maidenname,'') like '%'+ @StaffName + '%')  
 or (@StaffName is null or ISNULL(sf.NickName,'') like '%'+ @StaffName + '%'))  
 and (@IDNumber is null or ISNULL(sf.IDNum,'') like '%'+ @IDNumber + '%')  
 and (@GenderList is null or CharIndex(',' + convert(varchar,sf.Gender) +',' ,  ',' + @GenderList + ',') > 0)  
  and (@DivisionList is null or CharIndex(',' + convert(varchar,sf.DepartmentId) +',' ,  ',' + @DivisionList + ',') > 0)  
and (@RegionList is null or CharIndex(',' + convert(varchar,sa.Region) +',' ,  ',' + @RegionList + ',') > 0)  
 and ((@ContactDetails is null or ISNULL(sf.Cell,'') like '%'+ @ContactDetails + '%')  
 or (@ContactDetails is null or ISNULL(sf.Tel,'') like '%'+ @ContactDetails + '%')  
 or (@ContactDetails is null or ISNULL(sf.Email,'') like '%'+ @ContactDetails + '%'))  
 and (@City is null or ISNULL(sa.City,'') like '%'+ @City + '%')  
 and (@Suburb is null or ISNULL(sa.Address3,'') like '%'+ @Suburb + '%')  
 and (@Country is null or ISNULL(sa.Country,'') like '%'+ @Country + '%')  
 and (@Type is null or CharIndex(',' + convert(varchar,'Staff') +',' ,  ',' + @Type + ',') > 0)
 and (@StaffNum is null or ISNULL(sf.StaffNum,'') like '%'+ @StaffNum + '%')  
 and ((isnull(@Company,'') = '' and isnull(@Position,'') = '') or (hsf.StaffID is not null))  
 and ((isnull(@EducationDetails,'') = '' and isnull(@OtherSkills,'') = '') or (esf.StaffID is not null)) 
 and (isnull(@PreferredLanguageList,'')='' or (CharIndex(',' + convert(varchar,sf.PrefferedLanguage1) +',' ,  ',' + @PreferredLanguageList + ',') > 0
 or CharIndex(',' + convert(varchar,sf.PrefferedLanguage2) +',' ,  ',' + @PreferredLanguageList + ',') > 0)) 
 and (@JobRolesList is null or sa.StaffID in (select StaffID from StaffJobRoleMapping 
 where CharIndex(',' + convert(varchar,JobRoleID) +',' ,  ',' + @JobRolesList + ',') > 0)) 
  and (@RaceList is null or @RaceList='-1')

 Insert into @TalentSearch  
 select sf.StaffDetailsID,sf.StaffPicture,ISNULL(sf.Firstname,'')+' '+ISNULL(sf.Surname,'') StaffName,sf.Firstname,sf.Surname,sf.EmailAddress,  
 sf.TelNumber1,sa.Region,sa.City,sa.Country,'Onboarding',0,0,sa.Address3,null,gn.Value GenderName,null
 from StaffDetails sf left join StaffOnboardAddress sa on sf.StaffDetailsID= sa.StaffDetailID
 left join Lookup gn on sf.GenderID= gn.LookupID
 left join Onboarding ob on sf.StaffDetailsID= ob.StaffDetailID  
 left join (select DISTINCT StaffDetailID from @EduStaffDetailIDs) esf on esf.StaffDetailID=sf.StaffDetailsID  
 left join (select DISTINCT StaffDetailID from @HisStaffDetailIDs) hsf on hsf.StaffDetailID=sf.StaffDetailsID  
 where (ob.IsConverted is null or ob.IsConverted!='true') and (sa.AddressType='Physical Address' or sa.StaffOnboardAddressID is null)  
 and ((@StaffName is null or ISNULL(sf.Firstname,'') like '%'+ @StaffName + '%')  
 or (@StaffName is null or ISNULL(sf.Surname,'') like '%'+ @StaffName + '%')  
 or (@StaffName is null or ISNULL(sf.Maidenname,'') like '%'+ @StaffName + '%'))  
 and (@IDNumber is null or ISNULL(sf.IDNumber,'') like '%'+ @IDNumber + '%')  
 and (@GenderList is null or CharIndex(',' + convert(varchar,sf.GenderID) +',' ,  ',' + @GenderList + ',') > 0)  
 and (@DivisionList is null or CharIndex(',' + convert(varchar,sf.DepartmentId) +',' ,  ',' + @DivisionList + ',') > 0)  
  and (@RegionList is null or CharIndex(',' + convert(varchar,sa.Region) +',' ,  ',' + @RegionList + ',') > 0)  
 and ((@ContactDetails is null or ISNULL(sf.TelNumber1,'') like '%'+ @ContactDetails + '%')  
 or (@ContactDetails is null or ISNULL(sf.EmailAddress,'') like '%'+ @ContactDetails + '%'))  
 and (@City is null or ISNULL(sa.City,'') like '%'+ @City + '%')  
 and (@Suburb is null or ISNULL(sa.Address3,'') like '%'+ @Suburb + '%')  
 and (@Country is null or ISNULL(sa.Country,'') like '%'+ @Country + '%')  
 --and (@Type is null or @Type='Onboarding')  
 and (@Type is null or CharIndex(',' + convert(varchar,'Onboarding') +',' ,  ',' + @Type + ',') > 0)
 and (@StaffNum is null or ISNULL(sf.StaffNum,'') like '%'+ @StaffNum + '%')  
 and ((isnull(@Company,'') = '' and isnull(@Position,'') = '') or (hsf.StaffDetailID is not null))  
 and ((isnull(@EducationDetails,'') = '' and isnull(@OtherSkills,'') = '') or (esf.StaffDetailID is not null)) 
 and (isnull(@PreferredLanguageList,'')='' or @PreferredLanguageList='-1')
 and (isnull(@JobRolesList,'')='' or @JobRolesList='-1')
 and (@RaceList is null or CharIndex(',' + convert(varchar,sf.RaceID) +',' ,  ',' + @RaceList + ',') > 0)
  
 Declare @TALENTCOUNT INT  
 --Count Query  
 select @TALENTCOUNT=COUNT(ts.StaffID) from @TalentSearch ts where ((@ShowBooked = 0 AND @ShowAvailable = 0) or (@ShowBooked = 1 AND @ShowAvailable = 0 AND ISNULL(ts.IsBooked,0) = 1)  
 or (@ShowBooked = 0 AND @ShowAvailable = 1 AND ISNULL(ts.IsBooked,0) = 0) or (@ShowBooked = 1 AND @ShowAvailable = 1))  
  
 --SP  
 select @TALENTCOUNT [RowCount],ts.StaffID,ts.StaffPicture,ts.StaffName,ts.Firstname,ts.Surname,  
 ts.Email,ts.Cell,ts.Region,ts.City,ts.Country,ts.Type,ts.IsBooked,ts.IsBookingDetails,ts.Region,
 ts.Address3,ts.ForeignNationalName,ts.GenderName,ts.Roles
 from @TalentSearch ts  
 where ((@ShowBooked = 0 AND @ShowAvailable = 0) or (@ShowBooked = 1 AND @ShowAvailable = 0 AND ISNULL(ts.IsBooked,0) = 1)  
 or (@ShowBooked = 0 AND @ShowAvailable = 1 AND ISNULL(ts.IsBooked,0) = 0) or (@ShowBooked = 1 AND @ShowAvailable = 1))  
 order by  
 CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'  
    THEN ts.Firstname END ASC,  
    CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'  
    THEN ts.Firstname END DESC,  
 CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'  
    THEN ts.Surname END ASC,  
    CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'  
    THEN ts.Surname END DESC,  
 CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'  
    THEN ts.Email END ASC,  
    CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'  
    THEN ts.Email END DESC,  
 CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'  
    THEN ts.Cell END ASC,  
    CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'  
    THEN ts.Cell END DESC,  
 CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'  
    THEN ts.Region END ASC,  
    CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'  
    THEN ts.Region END DESC,  
 CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'  
    THEN ts.City END ASC,  
    CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'  
    THEN ts.City END DESC,  
 CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'  
    THEN ts.Country END ASC,  
    CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'  
    THEN ts.Country END DESC,  
 CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'  
    THEN ts.Type END ASC,  
    CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'  
    THEN ts.Type END DESC, 
CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'  
    THEN ts.IsBooked END ASC,  
    CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'  
    THEN ts.IsBooked END DESC, 
CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'  
    THEN ts.Address3 END ASC,  
    CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'  
    THEN ts.Address3 END DESC, 
CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'  
    THEN ts.ForeignNationalName END ASC,  
    CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'  
    THEN ts.ForeignNationalName END DESC,
CASE WHEN @SortBy = 13 AND @SortOrder = 'ASC'  
    THEN ts.GenderName END ASC,  
    CASE WHEN @SortBy = 13 AND @SortOrder = 'DESC'  
    THEN ts.GenderName END DESC,
CASE WHEN @SortBy = 13 AND @SortOrder = 'ASC'  
    THEN ts.Roles END ASC,  
    CASE WHEN @SortBy = 13 AND @SortOrder = 'DESC'  
    THEN ts.Roles END DESC,
 CASE WHEN @SortBy = 0  
    THEN ts.Firstname END ASC  
 OFFSET     @Start ROWS       -- skip 10 rows  
 FETCH NEXT @Length ROWS ONLY  
  
  
 --STATUS LIST  
 Declare @StatusViewColumn Table  
 (  
 StatusID int,  
 Color nvarchar(max),  
 Position int  
 )  
  
 insert into @StatusViewColumn  
 select StatusID,StatusColor,Position from StatusViewColumn  
 where UserID=@UserID and ClassType='TalentSearchStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0  
  
 Declare @UserCount int=0  
 set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)  
 if @UserCount = 0  
 BEGIN  
 insert into @StatusViewColumn  
 select StatusID,StatusColor,Position from StatusViewColumn  
 where RoleID=@RoleID and ClassType='TalentSearchStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0  
 END  
  
 select SL.StatusID,  
 (Case WHEN SL.StatusID=0 THEN CONVERT(decimal(18,2),SL.Value) ELSE CONVERT(decimal(18,2),ISNULL(SLCOUNT.Value,0)) END) as Value,  
 SL.Status as Status,ISNULL(SLCOUNT.Count, 0) as Count,  
 REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from  
 (select 0 as StatusID,0 as Count, 'Staff' as Status,0 as Value  
 union select -1 as StatusID,0 as Count, 'Onboarding' as Status,0 as Value) SL  
 JOIN @StatusViewColumn SVC  
 ON SL.StatusID = SVC.StatusID  
 lEFT JOIN (  
 Select Count(ts.StaffID) as Count,  
 0 as Value  
 ,ts.Type as Status   
 from @TalentSearch ts  
 where ((@ShowBooked = 0 AND @ShowAvailable = 0) or (@ShowBooked = 1 AND @ShowAvailable = 0 AND ISNULL(ts.IsBooked,0) = 1)  
 or (@ShowBooked = 0 AND @ShowAvailable = 1 AND ISNULL(ts.IsBooked,0) = 0) or (@ShowBooked = 1 AND @ShowAvailable = 1))  
 Group by Type  
 ) SLCOUNT  
 ON SL.Status=SLCOUNT.Status  
 order by SVC.Position  
END
GO