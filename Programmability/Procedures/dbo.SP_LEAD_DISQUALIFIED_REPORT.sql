SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_LEAD_DISQUALIFIED_REPORT](
@DateFrom datetime,
@DateTo datetime,
@SalesConsIDs nvarchar(max),
@IsAdmin bit,
@UserID int,
@IsSalesBoard bit
)
AS
BEGIN
Declare @LeadStatus Table 
(
	LookupID int,
	Value varchar(100)
)
Declare @DisqualifiedStatusID int=CONVERT(int,isnull((select Top 1 SettingValue from SystemSetting where SettingName='LEAD_DISQUALIFIED_STATUS'),'-1'))
if @IsSalesBoard=1
BEGIN
	 Declare @Status varchar(100)=(select Top 1 Value from Lookup 
	 where Class='LeadStatus' and ((@DisqualifiedStatusID=-1 and Value='disqualified') or LookupID=@DisqualifiedStatusID)) 

    Insert into @LeadStatus(LookupID,Value)
	select ls.LookupID,ls.Value from SalesBoardStatusLink sb
	join Lookup ls on sb.StatusID=ls.LookupID and sb.Type='Lead'
	 where ls.Class='LeadStatus' and ls.Value like '%'+@Status+'%' 
END
ELSE
BEGIN
	 Insert into @LeadStatus(LookupID,Value)
	select LookupID,Value from Lookup 
	 where Class='LeadStatus' and ((@DisqualifiedStatusID=-1 and Value='disqualified') or LookupID=@DisqualifiedStatusID) 
END

IF (@IsAdmin IS NULL)
BEGIN
DECLARE @UserLevel Varchar(500) = (Select UL.Userlevel From USers U Left Join UserLevel UL ON U.UserLevelID = UL.UserLevelID Where U.USerID = @UserID)
SET @IsAdmin = CASE WHEN @UserLevel LIKE '%Administrator%' THEN 1 ELSE 0 END
END

Declare @DivisionIDs Table
(
  DivisionID int
)

DECLARE @IsSalesManager as bit

set @IsSalesManager = (Select ISNULL(IsSalesManager,0) From Users U Left Join Staff S ON U.StaffID = S.StaffID Where U.UserID = @UserID)

DECLARE @UserModuleID int
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'MiLeads')

IF @IsSalesManager = 1 AND ISNULL(@IsAdmin,0) = 0
BEGIN
	INSERT INTO @DivisionIDs
	select DivisionID from UserDivisions where UserID = @UserID
END

SELECT ln.LeadID, ln.Description into #LeadLostNotes from (
   Select LeadID, 
   Description,
   ROW_NUMBER() OVER (PARTITION BY LeadID ORDER BY Date DESC) as rn
   From Notes 
   where ltrim(rtrim(isnull(Subject,'')))='Lead Disqualified' and LeadID is not null
) ln WHERE ln.rn = 1

Select 
ld.LeadID,
et.Company,
isnull(ec.FirstName,'')+' '+isnull(ec.Surname,'') AS CompanyContact,
sb.Value AS SalesBoard,
ld.LeadName AS DealName,
pb.Value AS Probability,
ld.InitialAmount AS DealValue,
isnull(sc.FirstName,'') + ' ' + isnull(sc.Surname,'') AS SalesConsultant,
LDS.[Date] as DisqualifiedStatusDate,
lr.Value DisqualifiedReason,
llr.Value DisqualifiedSubReason,
nt.Description DisqualifiedComments
from LeadDetails ld 
join @LeadStatus ls on ld.StatusID=ls.LookupID
LEFT JOIN Entity et on ld.EntityID=et.EntityID
LEFT JOIN EntityContact ec on ld.EntityContactID=ec.EntityContactID
LEFT JOIN Lookup sb on ld.SalesboardID=sb.LookupID and sb.Class='Salesboard'
LEFT JOIN Lookup pb on ld.ProbabilityID=pb.LookupID and pb.Class='pipelineprobability'
LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) sc ON LD.SalesConsID = sc.StaffID
LEFT JOIN (Select UserID, StaffID, FirstName, Surname From Users) su ON sc.StaffID = su.StaffID
LEFT JOIN (Select LeadID, MAX(Date) as [Date] From LeadStatusLog Group By LeadID) lds ON ld.LeadID = lds.LeadID
LEFT JOIN Lookup lr on ld.RejectReasonID=lr.LookupID and lr.Class='LeadDisqualifiedReason'
LEFT JOIN LinkLookup llr on ld.RejectSubReasonID=llr.LinkLookupID and llr.Class='LeadDisqualifiedSubReason'
LEFT JOIN #LeadLostNotes nt ON ld.LeadID = nt.LeadID
where isnull(isDeal,0)=0
AND (@DateFrom IS NULL OR CAST(LDS.[Date] as DATE) >= CAST(@DateFrom as DATE))
AND (@DateTo IS NULL OR CAST(LDS.[Date] as DATE) <= CAST(@DateTo as DATE))
AND (@SalesConsIDs = '' OR CharIndex(',' + convert(varchar,LD.SalesConsID ) +',' ,  ',' + @SalesConsIDs + ',') > 0)
AND (@IsAdmin='true' or ((@IsSalesManager = 0 AND su.UserId = @UserID) OR (@IsSalesManager = 1 AND LD.DivisionID IN (select DivisionID from @DivisionIDs))))
END
GO