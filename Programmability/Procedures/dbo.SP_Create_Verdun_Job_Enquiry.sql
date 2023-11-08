SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Create_Verdun_Job_Enquiry] (@EntityID INT,@JobTypeID INT,@JobSubTypeID INT, 
										@JobStatusID INT,@DocumentFile VARCHAR(500),@JobDescription VARCHAR(500),@IsAllDiv INT, 
										@InActive INT,@MachineID INT)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2019/08/11
Last modified by  :     
Last modified     :     

***************************************************************************/
BEGIN
	DECLARE @date DATETIME = SYSDATETIME()
	DECLARE @flag BIT = 0
	DECLARE @DivisionID INT = 0;

	IF EXISTS (SELECT * FROM Lookup WHERE IsAllDiv = 1 AND Class = 'divisions')
	BEGIN
		SET @DivisionID = (SELECT TOP 1 LookupID FROM Lookup WHERE IsAllDiv = @IsAllDiv AND Class = 'divisions')
	END
	ELSE
	BEGIN
		SET @DivisionID = (SELECT TOP 1 LookupID FROM Lookup WHERE Class = 'divisions')
	END

	DECLARE @entity_contact_id INT = (select Top 1 EntityContactID from EntityContact where EntityID=@EntityID and IsDefault=1)

	INSERT INTO Projects(EntityID, EntityContactID, ProjectTypeID, ProjectSubTypeID,ProjectStateID, ProjectNotes, isJob, DivID, DateAdded)
		VALUES (@EntityID, @entity_contact_id, @JobTypeID, @JobSubTypeID,@JobStatusID,@JobDescription, 1, @DivisionID, GetDate())
	Declare @job_id INT = SCOPE_IDENTITY()

	INSERT INTO JobMachine(JOBID,MachineID,EntityID)
	VALUES(@job_id,@MachineID,@EntityID)

	SELECT @job_id
END
GO