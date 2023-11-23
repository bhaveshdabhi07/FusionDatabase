SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_CLAIM_BY_ID](@DocID bigint,@IsAdmin bit,@IsRestrictClaim bit,@UserID int,@StaffID int)
AS
--Created by : MUBIN SAIYED
--Created date : 2019/05/18
--Modified by : MUBIN SAIYED
--Last modified : 2019/05/29

DECLARE @DisplayAccountNumber varchar(10) = (select SettingValue from SystemSetting where SettingName = 'DISPLAY_ACCOUNT_NUMBER_WITH_COMPANY')

select DocNo,DocID,CreatedBy,DateCreated,DateCompleted,DocType,DocStatus,ClientPO,Memo,PreviousDocID,ClientID,SupplierID,SupplierName,StockID, 
StockCode,StockDescription,Currency,ROE,Qty,Length,SerialNumber,PriceCategoryID,CostPriceEx,
ROUND((CostPriceEx) * ((100 + clm.Tax) / 100),2)  as [CostPriceExIncVat],
PriceEx,TaxTypeID,Tax,FromContainerID,ToContainerID,
DivisionID,ProjectID,AssetID,ReportCategoryID,ProcessedBy,BankAccountID,PODocID,setreminder,ReminderDate,OverrideGLCodeID,DocumentName,BillingStatus,
JobDepartmentID,ActualClaimDate,CreatedName,Firstname,Surname,AuthorisedName,DivisionName,
ClientName + (CASE WHEN @DisplayAccountNumber = 'TRUE' THEN ' - ' + clm.ClientAccountNo ELSE '' END) as  ClientName,ProjectName,JobDepartmentName,ApprComments,
Claims_Urgent,Appr1,Appr2,Appr3,isAppr1,isAppr2,isAppr3,Workcode,TaskID,SubTaskID,WorkcodeDetail,StaffPicture as StaffPic,StaffPictureAppr1,StaffPictureAppr2
,StaffPictureAppr3,Appr1Name,Appr2Name,Appr3Name,ReferenceName
from V_CLAIM_LIST clm  where DocID=@DocID AND 
((@IsRestrictClaim = 1 and ((clm.ProjectID in (select ProjectID from ProjectManagers where StaffID = @StaffID)) or clm.CreatedBy = @UserID)) OR
(@IsRestrictClaim= 0 and (@IsAdmin =1 or (@IsAdmin= 0 and (clm.CreatedBy in 
(select usr.UserID  from Users usr 
where usr.UserID IN (select UserID from OnlineClaimApproval where ForUserID = @UserID)
or UserID = @UserID))))))
GO