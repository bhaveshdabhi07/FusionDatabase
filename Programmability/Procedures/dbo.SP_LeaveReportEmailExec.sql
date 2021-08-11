SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_LeaveReportEmailExec] as


Insert into  LeaveReport
(
Apporval
,IsExec
)

Select Distinct

F.StaffID
,1

from [OnlineLeaveApproval] LO
left join users s on LO.UserID = S.UserID 
--LEFT JOIN [OnlineLeaveApproval] LO ON LO.UserID = S.UserID 
LEFT JOIN Users SM ON LO.ForUserID = SM.UserID 
Left Join Users F on LO.ForUserID = F.UserID 
Left join Staff D on D.StaffID=F.StaffID
where isnull(D.IsReceiveMail,0)=1 and isnull(D.IsonlineLeaveApprove,0)=1
GO