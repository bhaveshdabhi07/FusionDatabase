SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_SAVE_LABEL_CONFIG]
@UserLevelID int = null,
@JobTypeID BIT = null,
@IsQLink INT = null,
@Module varchar(100) = null,
@LabelData LabelArray readonly

as

--Created by	: Harsh Mehta
--Created date	: 18-11-2022
--Modified by	: 
--Last modified : 	
--Comments		: 

DECLARE @EnableJobTypeConfig varchar(50) = (select SettingValue from SystemSetting where SettingName = 'LOAD_JOBS_BASED_ON_JOB_TYPES')

IF(ISNULL(@IsQLink,0) = 0)
BEGIN

	DECLARE @UserLevelList Table
	(
		UserLevelID int
	)

	DECLARE @JobTypeList Table
	(
		JobTypeID int
	)

	DECLARE @LabelIDs Table
	(
		LabelID int
	)

	insert into @LabelIDs
	select ID from @LabelData where [Type] = 'Label'

	IF(@EnableJobTypeConfig = 'TRUE' AND @Module = 'JOBS')
	BEGIN
		IF(@JobTypeID IS NOT NULL)
		BEGIN
			insert into @JobTypeList
			values(@JobTypeID)
		END
		ELSE
		BEGIN
			insert into @JobTypeList
			select LookupID from Lookup where Class = 'JobType'

			insert into @JobTypeList
			values(null)
		END
	END

	IF(@UserLevelID IS NOT NULL)
	BEGIN
		insert into @UserLevelList
		values(@UserLevelID)
	END
	ELSE
	BEGIN
		insert into @UserLevelList
		select UserLevelID from UserLevel
	END

	IF(@EnableJobTypeConfig = 'TRUE' AND @Module = 'JOBS')
	BEGIN
		delete from OnlineLabelSetupPermission 
		where LabelID IN (select LabelID from @LabelIDs) 
		AND UserLevelID IN (select UserLevelID from @UserLevelList)
		AND (TypeID IN (select JobTypeID from @JobTypeList) OR TypeID IS NULL)

		insert into OnlineLabelSetupPermission(UserLevelID,TypeID,LabelID,IsVisible,IsDisable,IsRequired,Color,LableDescription)
		select ul.UserLevelID,jt.JobTypeID,ld.ID,1,0,0,ld.Color,ld.Value
		from @LabelData ld
		CROSS JOIN @UserLevelList ul
		CROSS JOIN @JobTypeList jt
		where ld.[Type] = 'Label'
	END
	ELSE
	BEGIN
		delete from OnlineLabelSetupPermission 
		where LabelID IN (select LabelID from @LabelIDs) 
		AND UserLevelID IN (select UserLevelID from @UserLevelList)

		insert into OnlineLabelSetupPermission(UserLevelID,LabelID,IsVisible,IsDisable,IsRequired,Color,LableDescription)
		select ul.UserLevelID,ld.ID,1,0,0,ld.Color,ld.Value
		from @LabelData ld
		CROSS JOIN @UserLevelList ul
		where ld.[Type] = 'Label'	
	END

	IF((@UserLevelID IS NULL AND @EnableJobTypeConfig = 'TRUE' AND @Module != 'JOBS' AND @JobTypeID IS NULL) OR @EnableJobTypeConfig != 'TRUE')
	BEGIN
		update OnlineLabelSetup
		set LabelName = ld.Value
		from OnlineLabelSetup ls
		INNER JOIN (select * from @LabelData where [Type] = 'Label') ld on ls.LabelID = ld.ID
	END

	update ViewColumn
	set Label = ld.Value
	from ViewColumn vc
	INNER JOIN (select * from @LabelData where [Type] = 'Header') ld on vc.ViewColumnID = ld.ID
END
ELSE
BEGIN
	delete from OnlineLabelSetupPermission 
	where LabelID IN (select LabelID from @LabelIDs) 
	AND UserLevelID IN (select UserLevelID from @UserLevelList)

	insert into OnlineLabelSetupPermission(UserLevelID,LabelID,IsVisible,IsDisable,IsRequired,Color,LableDescription)
	select null,ld.ID,1,0,0,ld.Color,ld.Value
	from @LabelData ld
	where ld.[Type] = 'Label'	

	update OnlineLabelSetup
	set LabelName = ld.Value
	from OnlineLabelSetup ls
	INNER JOIN (select * from @LabelData where [Type] = 'Label') ld on ls.LabelID = ld.ID
END
GO