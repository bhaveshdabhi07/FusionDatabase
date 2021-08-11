SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE Procedure [dbo].[SP_GetWidgetLeaveChartData](
@UserID nvarchar(max),
@WidgetName varchar(5000),
@StartDate datetime,
@EndDate datetime,
@DivisionID NVARCHAR(MAX),
@BusinessUnit NVARCHAR(MAX),
@ReportCategoryID NVARCHAR(MAX)
)
AS

--Created By:		Freddy Schlechter
--Created Date:		2020-04-16
--Modified By:		
--Modified Date:	
--Comment:			

BEGIN

IF(@WidgetName = 'PendingLeave')
BEGIN
	Select 
	S.StaffPicture as [StaffImage],
	S.FirstName + ' ' + S.Surname as [UserName],
	LT.LeaveType as [LeaveTypeName],
	CAST(L.StartDate as date) as [StartDate],
	CAST(L.EndDate as date) as [EndDate]
	From Leave L
	Left Join Staff S
	ON L.UserID = S.StaffID
	Left Join Users U
	ON S.StaffID = U.UserID
	Left Join LeaveType LT
	ON L.LeaveTypeID = LT.LeaveTypeID
	left join Users Ap1
	on l.Appr1 = ap1.StaffID
	left join Users Ap2
	on l.Appr2 = ap2.StaffID
	left join Users Ap3
	on l.Appr3 = ap3.StaffID
	Left Join UserReportCategories UR
	ON U.UserID = UR.UserID
	Where ISNULL(L.isGranted,0) = 0 AND ISNULL(L.IsRejected,0) = 0 AND 
	(CharIndex(',' + convert(varchar,Ap1.UserID) +',' ,  ',' + @UserID + ',') > 0 OR 
	CharIndex(',' + convert(varchar,Ap2.UserID) +',' ,  ',' + @UserID + ',') > 0 OR 
	CharIndex(',' + convert(varchar,Ap3.UserID) +',' ,  ',' + @UserID + ',') > 0)
	AND (@DivisionID is null OR (CharIndex(',' + convert(varchar,L.DivID) +',' ,  ',' + @DivisionID + ',') > 0))
	AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
	AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
	AND CAST(L.StartDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
END

ELSE IF(@WidgetName = 'WhosOnLeave')
BEGIN 
	SElect
	S.StaffPicture as [StaffImage],
	S.FirstName + ' ' + S.Surname as [UserName],
	LT.LeaveType as [LeaveTypeName],
	CAST(L.StartDate as date) as [StartDate],
	CAST(L.EndDate as date) as [EndDate]
	From Leave L
	Left Join Staff S
	ON L.UserID = S.StaffID
	Left Join Users U
	ON S.StaffID = U.UserID
	Left Join LeaveType LT
	ON L.LeaveTypeID = LT.LeaveTypeID
	left join Users Ap1
	on l.Appr1 = ap1.StaffID
	left join Users Ap2
	on l.Appr2 = ap2.StaffID
	left join Users Ap3
	on l.Appr3 = ap3.StaffID
	Left Join UserReportCategories UR
	ON U.UserID = UR.UserID
	Where L.isGranted = 1
	AND (CharIndex(',' + convert(varchar,Ap1.UserID) +',' ,  ',' + @UserID + ',') > 0 OR 
	CharIndex(',' + convert(varchar,Ap2.UserID) +',' ,  ',' + @UserID + ',') > 0 OR 
	CharIndex(',' + convert(varchar,Ap3.UserID) +',' ,  ',' + @UserID + ',') > 0)
	AND (@DivisionID is null OR (CharIndex(',' + convert(varchar,L.DivID) +',' ,  ',' + @DivisionID + ',') > 0))
	AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
	AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
	AND GetDate() BETWEEN L.StartDate AND L.EndDate
END 
END
GO