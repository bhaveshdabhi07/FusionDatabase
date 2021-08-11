SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_Create_Lead_Kegtails] (@Company VARCHAR(100), @FirstName VARCHAR(100), @Surname VARCHAR(100),
@Email VARCHAR(100), @Telephone VARCHAR(100), @EntityType int, @ABC int, @SalesRegion int, @UDF1 varchar(50), @UDF2 varchar(10),@Message varchar(max),@DivisionID int)
AS
/*
DECLARE @company as VARCHAR(100) = 'Huddle Park'
DECLARE @Firstname as VARCHAR(100) ='Golf'
DECLARE @Surname as VARCHAR(100) ='Course'
DECLARE @Email as VARCHAR(100) ='golf@huddle.co.za'
DECLARE @Telephone as VARCHAR(100) ='012356987'
DECLARE @EntityType as int=25141
DECLARE @ABC as int =25134
DECLARE @SalesRegion as int =25105
DECLARE @UDF1 as varchar(50) ='50'
DECLARE @UDF2 as varchar(10) ='1'
DECLARE @Message as varchar(max)='Testing the Enquiry'
DECLARE @DivisionID as int =24859
*/
/***************************************************************************
Created by        :     Freddy Schlechter
Created date      :     2020/06/19
Last modified by  :     Freddy Schlechter
Last modified     :     2020/06/19 07:12

***************************************************************************/

CREATE TABLE TempLead (
Company VARCHAR(100),
Firstname VARCHAR(100),
Surname VARCHAR(100),
Email VARCHAR(100),
Telephone VARCHAR(100),
EntityType int,
ABC int,
SalesRegion int,
UDF1 varchar(50),
UDF2 varchar(10),
TextMessage varchar(max),
DivisionID int)

Insert Into TempLead 
Select
@company,
@Firstname,
@Surname,
@Email,
@Telephone,
@EntityType,
@ABC,
@SalesRegion,
@UDF1,
@UDF2,
@Message,
@DivisionID


Insert Into Entity (Company,LegalName,Switchboard,Email,EntityTypeID,ABCCatID,InActive,IsSupplier,Comments)
Select Distinct
T.Company,
T.Company,
T.Telephone,
T.Email,
T.EntityType,
T.ABC,
1,
0,
T.TextMessage
From TempLead T
Left Join Entity E
ON T.Company = E.Company
Where E.EntityID IS NULL

Insert Into EntityDivision (EntityID,DivisionID)
Select Distinct
E.EntityID,
T.DivisionID
From TempLead T
Left Join Entity E
ON T.Company = E.Company
Left Join EntityDivision ED
ON E.EntityID = ED.EntityID AND ED.DivisionID = T.DivisionID
Where ED.EntityDivisionID IS NULL

Insert Into EntityContact (Entityid,FirstName,Surname,Phone1,Cell,Email,EntityTypeID,ABCcatid,InActive,IsSupplier)
Select Distinct
E.EntityID,
T.Firstname,
T.Surname,
T.Telephone,
T.Telephone,
T.Email,
T.EntityType,
T.ABC,
1,
0
From TempLead T
Left Join Entity E
ON T.Company = E.Company
Left Join EntityContact EC
ON E.EntityID = EC.EntityID AND EC.FirstName = T.Firstname AND EC.Surname = T.Surname
Where EC.EntityContactID IS NULL

Insert Into EntityContactDivision (EntitycontactID,DivisionID)
Select Distinct
EC.EntityContactID,
T.DivisionID
From TempLead T
Left Join Entity E
ON T.Company = E.Company
Left Join EntityContact EC
ON E.EntityID = EC.EntityID AND EC.FirstName = T.Firstname AND EC.Surname = T.Surname
Left Join EntityContactDivision ED
ON EC.EntityContactID = ED.EntitycontactID AND ED.DivisionID = T.DivisionID
Where ED.ContactDivisionID IS NULL

Insert Into LeadDetails (EntityID,EntityContactID,LeadFromID,StatusID,DivisionID,Notes,DateCreated,EntityTypeID,ABCCatID,Sales_Region,LeadName)
Select Distinct
E.EntityID,
EC.EntityContactID,
(Select Top 1 LookupID From Lookup where Class = 'LeadFrom' AND Value LIKE '%Web%'),
(Select Top 1 LookupID From Lookup where Class = 'LeadStatus' AND Value LIKE '%New%'),
T.DivisionID,
T.TextMessage,
GetDate(),
T.EntityType,
T.ABC,
T.SalesRegion,
T.Company
From TempLead T
LEft Join Entity E
ON T.Company = E.Company
Left Join EntityContact EC
ON E.EntityID = EC.EntityID AND T.Firstname = EC.FirstName AND T.Surname = EC.Surname

Insert Into Notes (EntityID,EntityContactID,DivID,Date,Subject,Description,LeadID)
SElect Distinct
E.EntityID,
EC.EntityContactID,
T.DivisionID,
GetDate(),
E.Company,
T.TextMessage,
LD.LeadID
From TempLead T
LEft Join Entity E
ON T.Company = E.Company
Left Join EntityContact EC
ON E.EntityID = EC.EntityID AND T.Firstname = EC.FirstName AND T.Surname = EC.Surname
Left Join LeadDetails LD
ON E.EntityID = LD.EntityID AND EC.EntityContactID = LD.EntityContactID AND LD.LeadName = E.Company AND CAST(LD.DateCreated as date) = CAST(GetDAte() as date)


Insert Into CustomFieldValues (EntityID,CustomFieldID,CustomForm,Value,CapturedType)
Select Distinct
E.EntityID,
C.CustomFieldID,
1,
T.UDF1,
1
From TempLead T
LEft Join Entity E
ON T.Company = E.Company
Left Join CustomFields C
ON C.Fieldname LIKE '%Number of seats%'

Insert Into CustomFieldValues (EntityID,CustomFieldID,CustomForm,Value,CapturedType)
Select Distinct
E.EntityID,
C.CustomFieldID,
1,
CASE WHEN T.UDF2 = '1' THEN 'Yes' ELSE 'No' END,
1
From TempLead T
LEft Join Entity E
ON T.Company = E.Company
Left Join CustomFields C
ON C.Fieldname LIKE '%Currently Serve Cocktails%'

Drop Table TempLead
GO