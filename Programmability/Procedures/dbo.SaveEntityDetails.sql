SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SaveEntityDetails]
@FirstName varchar(max),
@Surname varchar(max),
@EmailID varchar(max),
@Telephone varchar(max),
@CompanyName varchar(max)
AS
DECLARE @currdate as date
DECLARE @EntityID as int
DECLARE @EntityContactID as int
DECLARE @ProbID as int
DECLARE @StatusID as int
DECLARE @FromID as int
DECLARE @NOTEID as int
SET @currdate = GetDate()

BEGIN
insert into Entity(Company,dateupdated, DateAdded)
values(@CompanyName, @currdate, @currdate)
SET @EntityID=SCOPE_IDENTITY()

insert into EntityContact(EntityID,FirstName, Surname,Phone1,Email,DateAdded,DateModified)
values(@EntityID, @FirstName, @Surname,@Telephone,@EmailID,@currdate,@currdate)
SET @EntityContactID=SCOPE_IDENTITY()

set @ProbID =(select top 1 LookupID from lookup where Class='pipelineprobability' and Value='10%')
set @StatusID =(select top 1 LookupID from lookup where Class='leadstatus' and Value='1. New Lead')
set @FromID =(select top 1 LookupID from lookup where Class='Leadfrom' and Value='Website Lead')
set @NOTEID =(select top 1 LookupID from lookup where Class='notetype' and Value='Web Lead Note')

insert into LeadDetails(EntityID,EntityContactID, ProbabilityID,InitialAmount,LeadFromID,StatusID,DivisionID)
values(@EntityID, @EntityContactID, @ProbID,0,@FromID,@StatusID,3028)

insert into Notes(EntityID,EntityContactID, Date,DivID,Notes,Subject)
values(@EntityID, @EntityContactID, @currdate,3028,'','Mifusion Online Enquiry')

END
GO