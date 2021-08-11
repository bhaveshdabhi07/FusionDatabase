SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_CREATE_ACTION_ENQUIRY]
@CompanyName varchar(max),
@FirstName varchar(max),
@Surname varchar(max),
@Email varchar(max),
@TelephoneNumber varchar(max),
@ActionGroup varchar(max),
@ActionType varchar(max),
@Message varchar(max),
@AnonymousPage bit

AS
/***************************************************************************
Created by        :     Freddy Schlechter
Created date      :     2019/11/11
Last modified by  :    
Last modified     :    

***************************************************************************/
--DECLARE @CompanyName varchar(max)
--DECLARE @FirstName  varchar(max)
--DECLARE @Surname varchar(max)
--DECLARE @Email varchar(max)
--DECLARE @TelephoneNumber varchar(max)
--DECLARE @ActionGroup varchar(max)
--DECLARE @ActionType varchar(max)
--DECLARE @Message varchar(max)
--DECLARE @DivID int
--SET @CompanyName = 'African Bank'
--SET @FirstName = 'African'
--SET @Surname = 'Bank'
--SET @Email = 'info@africanbank.co.za'
--SET @TelephoneNumber = '0123456789'
--SET @ActionGroup = '23579'
--SET @ActionType = '9'
--SET @Message = 'Testing the SP Message'
--SET @DivID = 1

Drop Table _ActionTemp

CREATE TABLE _ActionTemp (
[CompanyName] varchar(max),
[FirstName] varchar(max),
[Surname] varchar(max),
[Email] varchar(max),
[TelephoneNumber] varchar(max),
[ActionGroup] varchar(max),
[ActionType] varchar(max),
[Message] varchar(max),
[AnonymousPage] bit,
[DivID] int);

Insert Into _ActionTemp (CompanyName,FirstName,Surname,Email,TelephoneNumber,ActionGroup,ActionType,Message,[AnonymousPage],DivID)
Values (
@CompanyName,
@FirstName,
@Surname,
@Email,
@TelephoneNumber,
@ActionGroup,
@ActionType,
@Message,
@AnonymousPage,
(Select Top 1 LookupID From Lookup where class = 'Divisions'))

IF @AnonymousPage = 0
BEGIN

Insert Into Entity (Company,LegalName,DateAdded,InActive,Switchboard,Email,IsSupplier)
Select Distinct
A.CompanyName,
A.CompanyName,
GetDate(),
1,
A.TelephoneNumber,
A.Email,
0
From _ActionTemp A
Left Join EntityContact EC
ON A.Email = EC.Email
Left Join Entity E
ON E.EntityID = EC.EntityID
Where EC.EntityContactID IS NULL


Insert Into EntityDivision (EntityID,DivisionID)
Select Distinct
E.EntityID,
A.DivID
From _ActionTemp A
Left Join Entity E
ON A.Email = E.Email
Left Join EntityDivision ED
ON E.EntityID = ED.EntityID
Where ED.EntityDivisionID IS NULL AND E.Company = A.CompanyName

Insert Into EntityContact (EntityID,FirstName,Surname,Phone1,Cell,Email,InActive,IsSupplier)
Select Distinct
E.EntityID,
A.FirstName,
A.Surname,
A.TelephoneNumber,
A.TelephoneNumber,
A.Email,
0,
0
From _ActionTemp A
Left Join Entity E
ON A.Email = E.Email
Left Join EntityContact EC
ON E.EntityID = EC.EntityID AND EC.Email = A.Email
Where EC.EntityContactID IS NULL

Insert Into EntityContactDivision (EntityContactId,DivisionId)
Select Distinct
EC.EntityContactID,
A.DivID
From _ActionTemp A
Left Join EntityContact EC
ON EC.FirstName = A.FirstName AND EC.Surname = A.Surname AND EC.Email = A.Email AND EC.Phone1 = A.TelephoneNumber
Left Join EntityContactDivision ED
ON EC.EntityContactID = ED.EntitycontactID
Where ED.ContactDivisionID IS NULL


Insert Into LeadDetails (EntityID,EntityContactID,LeadFromID,StatusID,DivisionId,DateCreated,IsDeal,LeadName)
Select Distinct
MAX(EC.EntityID),
MAX(EC.EntityContactID),
(Select Top 1 LookupID From Lookup where Class = 'LeadFrom'),
(Select Top 1 LookupID From Lookup where Class = 'LeadStatus'),
A.DivID,
GetDate(),
0,
A.CompanyName
From _ActionTemp A
Left Join EntityContact EC
ON A.Email = EC.Email
Group By A.DivID,A.CompanyName

INSERT INTO Activity(AddedByID, DivID, DateAdded, EntityContactID, Comments, DateAction, DateNextAction, EntityID, ActionSectionID,ActivityTypeID,ActivityOutcomeID)
SELECT DISTINCT
(SElect Top 1 USerID From Users Where USername LIKE '%Admin%'),
      A.DivID,
      GETDATE(),
      MAX(EC.EntityContactID),
  A.[Message],
      GETDATE(),
      GETDATE()+1,
      MAX(EC.EntityID),
      A.ActionGroup,
  A.ActionType,
  MIN(AGM.StatusID)
From _ActionTemp A
Left Join EntityContact EC
On A.Email = EC.Email
Left Join (Select MIN(Position) AS [Position],Min(StatusID) as [StatusID],ActionGroupID From ActionStatusMapping AM Left Join Lookup L On AM.StatusID = L.LookupID Where L.Class = 'ActOutcome' Group By ActionGroupID) AGM
ON A.ActionGroup = AGM.ActionGroupId
Group By A.DivID,A.Message,A.ActionGroup,A.ActionType,AGM.ActionGroupId


Select SCOPE_IDENTITY() From Activity

--RETURN (Select Top 1 SCOPE_IDENTITY() From Activity)
END

IF @AnonymousPage = 1
BEGIN
INSERT INTO Activity(AddedByID, DivID, DateAdded, EntityContactID, Comments, DateAction, DateNextAction, EntityID, ActionSectionID,ActivityTypeID,ActivityOutcomeID)
SELECT DISTINCT
(SElect Top 1 USerID From Users Where USername LIKE '%Admin%'),
      A.DivID,
      GETDATE(),
      MAX(EC.EntityContactID),
  A.[Message],
      GETDATE(),
      GETDATE()+1,
      E.EntityID,
      AGroup.LookupID,
  AType.LookupID,
  MIN(AGM.StatusID)
From _ActionTemp A
Left Join (Select Top 1 EntityID,Company From Entity Where Company = @CompanyName) E
On A.CompanyName = E.Company
Left Join EntityContact EC
ON E.EntityID = EC.EntityID
Left Join Lookup AGroup
ON A.ActionGroup = AGroup.Value AND AGroup.Class = 'actiongroup'
Left Join Lookup AType
ON A.ActionType = ATYPE.Value AND AType.Class = 'activity type'
Left Join (Select MIN(Position) AS [Position],Min(StatusID) as [StatusID],ActionGroupID From ActionStatusMapping AM Left Join Lookup L On AM.StatusID = L.LookupID Where L.Class = 'ActOutcome' Group By ActionGroupID) AGM
ON AGroup.LookupID = AGM.ActionGroupId
Group By A.DivID,A.Message,AGroup.LookupID,AType.LookupID,E.EntityID


Select SCOPE_IDENTITY() From Activity
END
GO