SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_PURCHASE_BY_ID]
(
    @DocID BIGINT,
    @IsAdmin BIT,
    @IsRestrictClaim BIT,
    @UserID INT,
    @StaffID INT
)
AS
BEGIN
   SET NOCOUNT ON;

    DECLARE @DisplayAccountNumber BIT;

    SELECT @DisplayAccountNumber = 
        CASE WHEN SettingValue = 'TRUE' THEN 1 ELSE 0 END
    FROM SystemSetting 
    WHERE SettingName = 'DISPLAY_ACCOUNT_NUMBER_WITH_COMPANY';

    -- Get list of accessible users for current user
    DECLARE @AccessibleUsers TABLE (UserID INT);
    INSERT INTO @AccessibleUsers(UserID)
    SELECT UserID 
    FROM Users 
    WHERE UserID IN (
        SELECT UserID 
        FROM OnlineClaimApproval 
        WHERE ForUserID = @UserID
    )
    UNION
    SELECT @UserID;

    -- Main select
    SELECT 
        clm.DocNo,
        clm.DocID,
        clm.CreatedBy,
        clm.DateCreated,
        clm.DateCompleted,
        clm.DocType,
        clm.DocStatus,
        clm.ClientPO,
        clm.Memo,
        clm.PreviousDocID,
        clm.ClientID,
        clm.SupplierID,
        clm.SupplierName,
        clm.StockID,
        clm.StockCode,
        clm.StockDescription,
        clm.Currency,
        clm.ROE,
        clm.Qty,
        clm.Length,
        clm.SerialNumber,
        clm.PriceCategoryID,
        clm.CostPriceEx,
        ROUND(clm.CostPriceEx * ((100 + clm.Tax) / 100), 2) AS CostPriceExIncVat,
        clm.PriceEx,
        clm.TaxTypeID,
        clm.Tax,
        clm.FromContainerID,
        clm.ToContainerID,
        clm.DivisionID,
        clm.ProjectID,
        clm.AssetID,
        clm.ReportCategoryID,
        clm.ProcessedBy,
        clm.BankAccountID,
        clm.PODocID,
        clm.setreminder,
        clm.ReminderDate,
        clm.OverrideGLCodeID,
        clm.DocumentName,
        clm.BillingStatus,
        clm.JobDepartmentID,
        clm.ActualClaimDate,
        clm.CreatedName,
        clm.Firstname,
        clm.Surname,
        clm.AuthorisedName,
        clm.DivisionName,
        CASE 
            WHEN @DisplayAccountNumber = 1 
            THEN clm.ClientName + ' - ' + clm.ClientAccountNo 
            ELSE clm.ClientName 
        END AS ClientName,
        clm.ProjectName,
        clm.JobDepartmentName,
        clm.ApprComments,
        clm.Claims_Urgent,
        clm.Appr1,
        clm.Appr2,
        clm.Appr3,
        clm.isAppr1,
        clm.isAppr2,
        clm.isAppr3,
        clm.Workcode,
        clm.TaskID,
        clm.SubTaskID,
        clm.WorkcodeDetail,
        clm.StaffPicture AS StaffPic,
        clm.StaffPictureAppr1,
        clm.StaffPictureAppr2,
        clm.StaffPictureAppr3,
        clm.Appr1Name,
        clm.Appr2Name,
        clm.Appr3Name,
        clm.ReferenceName
    FROM V_PURCHASE_LIST clm
    WHERE clm.DocID = @DocID
    AND (
        @IsRestrictClaim = 1 AND (
            clm.ProjectID IN (
                SELECT ProjectID 
                FROM ProjectManagers 
                WHERE StaffID = @StaffID
            )
            OR clm.CreatedBy = @UserID
        )
        OR
        @IsRestrictClaim = 0 AND (
            @IsAdmin = 1
            OR (
                @IsAdmin = 0 AND clm.CreatedBy IN (SELECT UserID FROM @AccessibleUsers)
            )
        )
    );
END
GO