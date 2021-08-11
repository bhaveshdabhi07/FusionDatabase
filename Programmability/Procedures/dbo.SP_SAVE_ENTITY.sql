SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_SAVE_ENTITY]
(
	@Company nvarchar(100),
	@Firstname nvarchar(100),
	@Surname nvarchar(100),
	@Email nvarchar(100),
	@ContactNo nvarchar(100),
	@SalesConsID int,
	@ABCCatID int,
	@LeadName nvarchar(100)
)
AS
BEGIN
	Declare @EntityId int
	Declare @EntityContact int
	Declare @DivisionID int
	Declare @StatusID int
	Declare @LeadID int

	select @StatusID=LookupID from Lookup where Class ='LeadStatus' and Value='New Lead'

	select Top 1 @EntityId=e.EntityID from Entity e
	join EntityContact ec on e.EntityID= ec.EntityID 
	where e.Company=@Company and e.Email=@Email and 
	ec.FirstName=@Firstname and ec.Surname=@Surname

	if(@EntityId is null)
	BEGIN
		Insert into Entity(Company,Email) values(@Company,@Email)
		set @EntityId=SCOPE_IDENTITY()
		Insert into EntityContact(EntityID,FirstName,Surname) values(@EntityId,@Firstname,@Surname)
		set @EntityContact=SCOPE_IDENTITY()
	ENd
	else
	BEGIN
		SELECT TOP 1 @EntityContact=EntityContactID FROM EntityContact where EntityID=@EntityId 
		and FirstName=@Firstname and Surname=@Surname
	END

	Insert into LeadDetails(EntityID,EntityContactID,DivisionID,LeadName,StatusID,SalesConsID,ABCCatID)
	values(@EntityId,@EntityContact,@DivisionID,@LeadName,@StatusID,@SalesConsID,@ABCCatID)

	set @LeadID=SCOPE_IDENTITY()
	select @LeadID EntityID
END
GO