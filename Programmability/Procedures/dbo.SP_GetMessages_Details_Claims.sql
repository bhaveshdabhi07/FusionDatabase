SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetMessages_Details_Claims]
(@StaffID int)
as


--Created by         :      Freddy Schlechter
--Created date             :      2019/05/14 19:26
--Last modified by   :       Hemendra Vanpariya
--Last modified            :     2025/09/12
-- commenta	           :   Change Total Logic

SELECT 
	EM.DocID,
	S.Firstname + ' ' + S.Surname as CreatedName,
	S.StaffPicture as StaffPic,
	AST.StockCode + '-' + AST.StockDescription AS StockCode,
	EM.ActualClaimDate AS ActualClaimDate,
	(ROUND((EM.CostPriceEx) * ((100 +EM. Tax) / 100),2) * EM.qty) AS Total,
	'Pending' AS DocStatus,
	(select StatusColor from StatusViewColumn svc join Lookup l on svc.StatusID = l.LookupID where l.Class = 'ClaimStatus' AND svc.ClassType = 'ClaimStatus' AND svc.isListStatus = 1 AND l.Value = EM.DocStatus AND (svc.UserID = (select UserID from Users where StaffID = @StaffID) OR svc.RoleID = (select UserlevelID from Users where StaffID = @StaffID))) as [StatusColor]
FROM EXPENDITURE_MASTER EM
Left Join AccStock AST
ON EM.StockID = AST.StockID
Left Join Users U
ON U.UserID = EM.CreatedBy
Left Join Staff S
ON S.StaffID = U.UserID
WHERE EM.DocType = 'Expense Claim' 
AND EM.DocStatus = 'Pending'
AND 
(
(EM.Appr1 = @StaffID AND isnull(EM.IsAppr1,0) = 0)
OR
(EM.Appr2 = @StaffID AND isnull(EM.IsAppr1,0) = 1 AND isnull(EM.IsAppr2,0) = 0 )
OR
(EM.Appr3 = @StaffID AND isnull(EM.IsAppr1,0) = 1 AND isnull(EM.IsAppr2,0) = 1 AND isnull(EM.IsAppr3,0) = 0)
)
GO