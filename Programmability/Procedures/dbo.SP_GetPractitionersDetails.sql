SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetPractitionersDetails]  
(  
@Start AS BIGINT,  
@Length AS BIGINT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max),  
@RoleID AS INT,  
@UserID AS INT,  
@BasicData NVARCHAR(MAX),  
@PractitionerIDs NVARCHAR(MAX),  
@Type NVARCHAR(MAX),  
@Region NVARCHAR(MAX),  
@SpecialityCode NVARCHAR(MAX),  
@Status NVARCHAR(MAX),
@IsNetworkProvider bit,
@Address3 NVARCHAR(MAX)
)  
AS  
----------------------------------------------------------  
--Created By : Bhavesh Dabhi  
--Created Date : 2021-04-15  
--Modified By :   
--Modified Date :   
--Comments :   
----------------------------------------------------------  
  
BEGIN  
  
if @Start IS NULL Set @Start = 0  
  
if @Length = -1 Set @Length = 2147483647  
  
if @SortOrder IS NULL Set @SortOrder = 'desc'  
  
if @SortBy IS NULL Set @SortBy = 0  
  
Declare @Count int=0  
  
Declare @PractList Table  
(  
PractitionerID int,  
[RowCount] int,  
PractitionerCode varchar(5000),  
Type varchar(5000),  
SpecialityCode varchar(5000),  
PracticeName varchar(5000),  
DoctorsName varchar(5000),  
Status varchar(5000),  
TypeColor varchar(5000),  
SpecialityCodeColor varchar(5000),  
IsNetworkProvider bit,
BankName varchar(1000),
AccountNumber varchar(1000),
BranchNo varchar(1000),
AccountName varchar(1000),
AccountType varchar(1000)
)  
  
  

  if @PractitionerIDs=0
    Begin
            INSERT INTO @PractList  
			Select  
			p.PractitionerID,  
			0,  
			p.PractitionerCode,  
			mt.Value as Type,  
			ms.Value as SpecialityCode,  
			p.PracticeName,  
			p.DoctorsName,  
			p.Status,  
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = p.MedicalTypeID AND isListStatus=1),  
			   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = p.MedicalTypeID AND isListStatus=1),'#000000')) as TypeColor,  
			'#000000' as SpecialityCodeColor,  
			p.IsNetworkProvider,
			b.Value as BankName,
			p.AccountNumber,
			p.BranchNo,
			p.AccountName,
			acct.Value as AccountType
			From Practitioner p  
			left join Lookup mt on p.MedicalTypeID = mt.LookupID  
			left join Lookup b on p.BankID = b.LookupID
			left join Lookup acct on p.AccountType = acct.LookupID
			left join LinkLookup ms on p.MedicalSpecialityID = ms.LinkLookupID  
			Where (@BasicData IS NULL OR p.PractitionerCode LIKE '%'+@BasicData+'%' OR p.PracticeName LIKE '%'+@BasicData+'%' OR p.DoctorsName LIKE '%'+@BasicData+'%')  
			AND (@Type is null OR CharIndex(',' + convert(varchar,p.MedicalTypeID) +',' ,  ',' + @Type + ',') > 0)  
			AND (@Region is null OR CharIndex(',' + convert(varchar,ISNULL(p.Region,p.PORegion)) +',' ,  ',' + @Region + ',') > 0)  
			AND (@SpecialityCode is null OR CharIndex(',' + convert(varchar,p.MedicalSpecialityID) +',' ,  ',' + @SpecialityCode + ',') > 0)  
			AND (@Status is null OR p.Status = @Status)  
			AND (@IsNetworkProvider = 0 OR (@IsNetworkProvider = 1 AND ISNULL(p.IsNetworkProvider,0) = 1))
			AND (@Address3 IS NULL OR p.Address3 LIKE '%'+@Address3+'%')  
End
Else
    Begin
            INSERT INTO @PractList  
			Select  
			p.PractitionerID,  
			0,  
			p.PractitionerCode,  
			mt.Value as Type,  
			ms.Value as SpecialityCode,  
			p.PracticeName,  
			p.DoctorsName,  
			p.Status,  
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = p.MedicalTypeID AND isListStatus=1),  
			   ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = p.MedicalTypeID AND isListStatus=1),'#000000')) as TypeColor,  
			'#000000' as SpecialityCodeColor,  
			p.IsNetworkProvider,
			b.Value as BankName,
			p.AccountNumber,
			p.BranchNo,
			p.AccountName,
			acct.Value as AccountType
			From Practitioner p  
			left join Lookup mt on p.MedicalTypeID = mt.LookupID  
			left join Lookup b on p.BankID = b.LookupID
			left join Lookup acct on p.AccountType = acct.LookupID
			left join LinkLookup ms on p.MedicalSpecialityID = ms.LinkLookupID  
			Where (@BasicData IS NULL OR p.PractitionerCode LIKE '%'+@BasicData+'%' OR p.PracticeName LIKE '%'+@BasicData+'%' OR p.DoctorsName LIKE '%'+@BasicData+'%')  

			AND (@PractitionerIDs is null OR CharIndex(',' + convert(varchar,p.PractitionerID) +',' ,  ',' + @PractitionerIDs + ',') > 0) 

			AND (@Type is null OR CharIndex(',' + convert(varchar,p.MedicalTypeID) +',' ,  ',' + @Type + ',') > 0)  
			AND (@Region is null OR CharIndex(',' + convert(varchar,ISNULL(p.Region,p.PORegion)) +',' ,  ',' + @Region + ',') > 0)  
			AND (@SpecialityCode is null OR CharIndex(',' + convert(varchar,p.MedicalSpecialityID) +',' ,  ',' + @SpecialityCode + ',') > 0)  
			AND (@Status is null OR p.Status = @Status)  
			AND (@IsNetworkProvider = 0 OR (@IsNetworkProvider = 1 AND ISNULL(p.IsNetworkProvider,0) = 1))
			AND (@Address3 IS NULL OR p.Address3 LIKE '%'+@Address3+'%')  
    End  



  
set @Count = (select COUNT(PractitionerID) from @PractList)  
  
update @PractList  
set [RowCount] = @Count  
  
select * from @PractList B  
ORDER BY  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 0 THEN B.PractitionerID END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 0 THEN B.PractitionerID END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 1 THEN B.PractitionerCode END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 1 THEN B.PractitionerCode END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 2 THEN B.Type END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 2 THEN B.Type END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 3 THEN B.SpecialityCode END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 3 THEN B.SpecialityCode END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 4 THEN B.PracticeName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 4 THEN B.PracticeName END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 5 THEN B.DoctorsName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 5 THEN B.DoctorsName END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 6 THEN B.Status END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 6 THEN B.Status END desc,  
CASE WHEN @SortOrder = 'asc' AND @SortBy = 7 THEN B.BankName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 7 THEN B.BankName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 8 THEN B.AccountNumber END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 8 THEN B.AccountNumber END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 9 THEN B.BranchNo END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 9 THEN B.BranchNo END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 10 THEN B.AccountName END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 10 THEN B.AccountName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 11 THEN B.AccountType END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 11 THEN B.AccountType END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 12 THEN B.IsNetworkProvider END,  
CASE WHEN @SortOrder = 'desc' AND @SortBy = 12 THEN B.IsNetworkProvider END desc 
OFFSET     @Start ROWS       -- skip 10 rows  
FETCH NEXT @Length ROWS ONLY  
  
  
Declare @StatusViewColumn Table  
(  
StatusID int,  
Color nvarchar(max),  
Position int  
)  
  
insert into @StatusViewColumn  
select StatusID,StatusColor,Position from StatusViewColumn  
where UserID=@UserID and ClassType='MedicalTypes' and isListStatus=1 AND ISNULL(isHidden,0) = 0  
  
Declare @UserCount int=0  
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)  
if @UserCount = 0  
BEGIN  
insert into @StatusViewColumn  
select StatusID,StatusColor,Position from StatusViewColumn  
where RoleID=@RoleID and ClassType='MedicalTypes' and isListStatus=1 AND ISNULL(isHidden,0) = 0  
END  
  
select SL.StatusID,  
UPPER(SL.Status) as Status,ISNULL(p.Count, 0) as Count,  
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from   
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='MedicalTypes') SL  
JOIN @StatusViewColumn SVC  
ON SL.StatusID = SVC.StatusID  
lEFT JOIN (Select Count(pp.PractitionerID) as Count  
,pp.Type as Status   
from @PractList pp  
Group by pp.Type) p  
ON SL.Status=p.Status  
order by SVC.Position  
  
END
GO