SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_Create_Project_Enquiry] (@JobType VARCHAR(100), @FirstName VARCHAR(100), @Surname VARCHAR(100),
										@Email VARCHAR(100), @CelNo VARCHAR(100), @Notes VARCHAR(500), @IsJob INT)
AS
/***************************************************************************
Created by        :     Ntombi Sikhosana
Created date      :     2019/03/28
Last modified by  :     Ntombi Sikhosana
Last modified     :     2019/04/05 07:46

***************************************************************************/
BEGIN
	DECLARE @msg VARCHAR(150) = 'Name: ' + @FirstName + ' ' + @Surname + ' Email Address: ' + @Email + ' Contact Number: ' +  @CelNo + ' Details: ' + @Notes
	DECLARE @date DATETIME = SYSDATETIME()
	DECLARE @DivisionID INT = 0
	DECLARE @ProjectStateID INT = (SELECT TOP 1 LookupID From Lookup WHERE Value LIKE '%NEW%' AND Class = 'ProjectState')
	DECLARE @flag BIT = 0

	IF EXISTS (SELECT * FROM Lookup WHERE IsAllDiv = 1 AND Class = 'divisions')
		BEGIN
			SET @DivisionID = (SELECT TOP 1 LookupID FROM Lookup WHERE IsAllDiv = 1 AND Class = 'divisions')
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

	ELSE IF ISNULL(@ProjectStateID, 0) = 0 AND @flag = 0
		BEGIN 
			SET @flag = 1
			SELECT 'ERROR! PROJECT STATE ID NOT FOUND.'
		END

	IF @flag = 0
		BEGIN
			IF EXISTS(SELECT * FROM EntityContact WHERE Email = @Email)
		BEGIN
			DECLARE @entity_contact_id INT = (SELECT TOP 1 EntityContactID FROM EntityContact WHERE Email = @Email)

			DECLARE @entity_id INT = (SELECT TOP 1 EntityID FROM EntityContact WHERE Email = @Email)

			INSERT INTO Projects(ProjectTypeID, isJob, DateModified, DateAdded, DateStart, DateEnd, EntityID, EntityContactID, ProjectNotes, DivID, ProjectStateID)
			VALUES(@JobType, @IsJob, @date, @date, @date, @date, @entity_id, @entity_contact_id, @msg, @DivisionID, @ProjectStateID)
		END
	ELSE
		BEGIN
			INSERT INTO Projects(ProjectTypeID, isJob, DateModified, DateAdded, DateStart, DateEnd, ProjectNotes, DivID, ProjectStateID)
			VALUES(@JobType, @IsJob, @date, @date, @date, @date, @msg, @DivisionID, @ProjectStateID)
		END
	END
END
GO