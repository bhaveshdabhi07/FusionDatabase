SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_SAVE_LABEL_CONFIG]  
@UserLevelID int = null,  
@TypeID int = null,  
@IsQLink INT = null,  
@Module varchar(100) = null,  
@ID int = null,  
@Value nvarchar(max) = null,  
@Color varchar(100) = null,  
@Type varchar(100) = null,
@OldValue varchar(8000) = null,
@NewValue varchar(8000) = null,
@UserID int = null 
as  
  
--Created by : Harsh Mehta  
--Created date : 18-11-2022  
--Modified by : Bhavesh Dabhi  
--Last modified : 2025/09/12   
--Comments  : Added code for adding the config log for label update
  
DECLARE @EnableJobTypeConfig varchar(50) = (select SettingValue from SystemSetting where SettingName = 'LOAD_JOBS_BASED_ON_JOB_TYPES')  
DECLARE @EnableTicketTypeConfig varchar(50) = (select SettingValue from SystemSetting where SettingName = 'ENABLE_TICKET_TYPE_CONFIGURATION')  
DECLARE @EnableProjectTypeConfig varchar(50) = (select SettingValue from SystemSetting where SettingName = 'ENABLE_PROJECT_TYPE_CONFIGURATION')
DECLARE @EnableLeadSalesboardConfig varchar(50) = (select SettingValue from SystemSetting where SettingName = 'ENABLE_SALES_BOARD_LEAD')
DECLARE @EnableDealSalesboardConfig varchar(50) = (select SettingValue from SystemSetting where SettingName = 'ENABLE_SALES_BOARD')

DECLARE @labelname varchar(200) = (select [Description] from OnlineLabelSetup where LabelID = @ID) 
  
IF(ISNULL(@IsQLink,0) = 0)  
BEGIN  
  
 IF(@Type = 'Label')  
 BEGIN  
  DECLARE @LabelCOUNT int = (select COUNT(*) from OnlineLabelSetupPermission where ((@UserLevelID IS NULL AND UserLevelID IS NULL) OR (@UserLevelID IS NOT NULL AND UserLevelID = @UserLevelID)) AND LabelID = @ID AND   
  ((((@EnableJobTypeConfig = 'TRUE' AND @Module = 'JOBS') OR (@EnableTicketTypeConfig = 'TRUE' AND @Module = 'TICKETREPORT') OR (@EnableProjectTypeConfig = 'TRUE' AND @Module = 'Projects')
   OR (@EnableLeadSalesboardConfig = 'TRUE' AND @Module = 'Lead') OR (@EnableDealSalesboardConfig = 'TRUE' AND @Module = 'Deal')
    OR (@Module = 'Action')) AND ((@TypeID IS NULL AND TypeID IS NULL) OR (@TypeID IS NOT NULL AND TypeID = @TypeID))) OR TypeID IS NULL))
  
  IF(@LabelCOUNT > 0)  
  BEGIN  
   update OnlineLabelSetupPermission  
   set LableDescription = @Value,Color = @Color,TypeID=@TypeID  
   where ((@UserLevelID IS NULL AND UserLevelID IS NULL) OR (@UserLevelID IS NOT NULL AND UserLevelID = @UserLevelID)) AND LabelID = @ID AND   
   ((((@EnableJobTypeConfig = 'TRUE' AND @Module = 'JOBS') OR (@EnableTicketTypeConfig = 'TRUE' AND @Module = 'TICKETREPORT') OR (@EnableProjectTypeConfig = 'TRUE' AND @Module = 'Projects')
   OR (@EnableLeadSalesboardConfig = 'TRUE' AND @Module = 'Lead') OR (@EnableDealSalesboardConfig = 'TRUE' AND @Module = 'Deal')
    OR (@Module = 'Action')) AND ((@TypeID IS NULL AND TypeID IS NULL) OR (@TypeID IS NOT NULL AND TypeID = @TypeID))) OR TypeID IS NULL)

	IF(@OldValue != @NewValue)
	BEGIN
		insert into ConfigurationAuditLog(ConfigType,RecordID,ParentID,Field,OldValue,NewValue,DateUpdated,UserID,LogType)
		select 'LabelConfig',LabelPermissionId,@ID,@labelname,@OldValue,@NewValue,GetDate(),@UserID, 'Update' from OnlineLabelSetupPermission where ((@UserLevelID IS NULL AND UserLevelID IS NULL) OR (@UserLevelID IS NOT NULL AND UserLevelID = @UserLevelID)) AND LabelID = @ID AND   
  ((((@EnableJobTypeConfig = 'TRUE' AND @Module = 'JOBS') OR (@EnableTicketTypeConfig = 'TRUE' AND @Module = 'TICKETREPORT') OR (@EnableProjectTypeConfig = 'TRUE' AND @Module = 'Projects')
   OR (@EnableLeadSalesboardConfig = 'TRUE' AND @Module = 'Lead') OR (@EnableDealSalesboardConfig = 'TRUE' AND @Module = 'Deal')
    OR (@Module = 'Action')) AND ((@TypeID IS NULL AND TypeID IS NULL) OR (@TypeID IS NOT NULL AND TypeID = @TypeID))) OR TypeID IS NULL)
	END
  END  
  ELSE  
  BEGIN  
   insert into OnlineLabelSetupPermission(UserLevelID,TypeID,LabelID,IsVisible,IsDisable,IsRequired,Color,LableDescription)  
   values(@UserLevelID,@TypeID,@ID,1,0,0,@Color,@Value)  

   declare @permID int = SCOPE_IDENTITY()

   insert into ConfigurationAuditLog(ConfigType,RecordID,ParentID,Field,OldValue,NewValue,DateUpdated,UserID,LogType)
   values('LabelConfig',@permID,@ID,@labelname,@OldValue,@NewValue,GetDate(),@UserID, 'Update')
  END  
  
  IF(@UserLevelID IS NULL AND @TypeID IS NULL)  
  BEGIN  
   update OnlineLabelSetup  
   set LabelName = @Value  
   where LabelID = @ID  
  END  
 END  
  
 IF(@Type = 'Header')  
 BEGIN  
  update ViewColumn  
  set Label = @Value  
  where ViewColumnID = @ID  

  insert into ConfigurationAuditLog(ConfigType,RecordID,ParentID,Field,OldValue,NewValue,DateUpdated,UserID,LogType)
   values('ColumnConfig',@ID,null,@labelname,@OldValue,@NewValue,GetDate(),@UserID, 'Update')
 END  
END  
ELSE  
BEGIN  
 IF(@Type = 'Label')  
 BEGIN  
  DECLARE @LCOUNT int = (select COUNT(*) from OnlineLabelSetupPermission where LabelID = @ID)  
  IF(@LabelCOUNT > 0)  
  BEGIN  
   update OnlineLabelSetupPermission  
   set LableDescription = @Value,Color = @Color  
   where LabelID = @ID  

   insert into ConfigurationAuditLog(ConfigType,RecordID,ParentID,Field,OldValue,NewValue,DateUpdated,UserID,LogType)
   select 'LabelConfig',LabelPermissionId,@ID,@labelname,@OldValue,@NewValue,GetDate(),@UserID, 'Update' 
   from OnlineLabelSetupPermission where LabelID = @ID
  END  
  ELSE  
  BEGIN  
   insert into OnlineLabelSetupPermission(LabelID,IsVisible,IsDisable,IsRequired,Color,LableDescription)  
   values(@ID,1,0,0,@Color,@Value)  

    declare @permID2 int = SCOPE_IDENTITY()

    insert into ConfigurationAuditLog(ConfigType,RecordID,ParentID,Field,OldValue,NewValue,DateUpdated,UserID,LogType)
   values('LabelConfig',@permID2,@ID,@labelname,@OldValue,@NewValue,GetDate(),@UserID, 'Update')
  END  
  
  update OnlineLabelSetup  
  set LabelName = @Value  
  where LabelID = @ID  
 END  
END
GO