SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_Manufacturing_CheckList_Save] (@ManufQCID int, @StockControlID int,@QCPassed bit,@UserID int,@Result varchar(500))
AS

--Created by	:	Hal Fynn
--Created date	:	2017/11/02 11:23
--Last modified	:	2017/11/02 11:23

DECLARE @RowCount int=(select COUNT(StockChecklistID) from AccStockChecklist where ManufQCID=@ManufQCID)

IF @RowCount = 0
	BEGIN
		INSERT INTO AccStockChecklist( ManufQCID,  StockControlID, QCPass, QCFail, CreatedByUserID, CreatedDate, CapturedResult)
		SELECT @ManufQCID, @StockControlID, ISNULL(@QCPassed,0), CASE WHEN isnull(@QCPassed,0) = 1 THEN 0 ELSE 1 END, @UserID, GETDATE(), left(@Result,500)
	END
ELSE
	BEGIN
		UPDATE AccStockChecklist
		SET
		StockControlID = @StockControlID, 
		QCPass = ISNULL(@QCPassed,0 ), 
		QCFail = CASE WHEN isnull(@QCPassed,0) = 1 THEN 0 ELSE 1 END, 
		CreatedByUserID = @UserID, 
		CreatedDate = GETDATE(), 
		CapturedResult = LEFT(@Result, 500)
		WHERE isnull(@ManufQCID,0) = @ManufQCID  AND  isnull(@ManufQCID,0) <> 0
	END
GO