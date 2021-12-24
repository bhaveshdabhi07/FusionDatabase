SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_Staff_Document_Insert]
(@StaffDocType StaffDocType readonly,
@OnboardingID int,
@StaffDetailId int)
as
Begin
Declare @StaffDocId int
select top 1 @StaffDocId=StaffDocId from @StaffDocType
 IF @StaffDocId = 0
	BEGIN
		Insert into StaffDoc(StaffDetailId,OnboardingID,LabelName,FileName,Description,DocumentTypeId,DateAdded)
		select @StaffDetailId,@OnboardingID,LabelName,FileName,Description,DocumentTypeId,GETDATE() from @StaffDocType
	END
 ELSE
	BEGIN
		Update StaffDoc 
		SET StaffDetailId=@StaffDetailId,LabelName=sd2.LabelName,FileName=sd2.FileName,Description=sd2.Description,
		DocumentTypeId=sd2.DocumentTypeId
		FROM StaffDoc sd1 INNER JOIN @StaffDocType sd2 ON sd1.StaffDocId = sd2.StaffDocId
	END
End
GO