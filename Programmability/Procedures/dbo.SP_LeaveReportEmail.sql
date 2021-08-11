SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_LeaveReportEmail] as

Insert into  LeaveReport
(
Apporval
)


select Distinct 
Appr1
from Staff where isActive =1
and isnull(Appr1,0)>0
and isnull(Appr1,0) in (Select  Appr1 from leave )
GO