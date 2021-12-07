SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_ProcessBoardPipelineStatusCount]
(
@start BIGINT = null,
@end BIGINT = null,
@Order Int = null,
@Column varchar(max) = null,
@UserId int = null,
@RoleID int = null,
@Name as Nvarchar(max),
@ProcessBoardID int = null
)
AS
/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     01/06/2021
Modified By		  :     
Last modified     :     
Comments		  :		
***************************************************************************/
SET ARITHABORT ON
BEGIN


Declare @StatusViewColumn Table
	(
	StatusID int,
	[Status] nvarchar(max),
	Color nvarchar(max),
	Position int,
	UseCustomColor bit
	)

	insert into @StatusViewColumn
	select StatusID,l.Value,StatusColor,Position,UseCustomColor from StatusViewColumn
	JOIN Lookup l on StatusID = l.LookupID
	where UserID=@UserId and ClassType='ProcessStatus' and ISNULL(isListStatus,0)=0 AND ISNULL(isHidden,0) !=1 and 
	((@ProcessBoardID IS NULL AND TempID IS NULL) OR (@ProcessBoardID IS NOT NULL AND TempID = @ProcessBoardID))
	 
	Declare @UserCount int=0
	set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
	if @UserCount = 0
	BEGIN
	insert into @StatusViewColumn
	select StatusID,l.Value,StatusColor,Position,UseCustomColor from StatusViewColumn
	JOIN Lookup l on StatusID = l.LookupID
	where RoleID=@RoleID and ClassType='ProcessStatus' and ISNULL(isListStatus,0)=0 AND ISNULL(isHidden,0)!=1 
	and ((@ProcessBoardID IS NULL AND TempID IS NULL) OR (@ProcessBoardID IS NOT NULL AND TempID = @ProcessBoardID))
	END


		Select svc.StatusID StatusID,svc.Status Status,ISNULL(y.Count,0) Count
		,ISNULL(null,'0.00') Total,
		ISNULL(null,'0') TotalQty,ISNULL(null,'0.00') WeightedForecast,ISNULL(null,'0') WeightedQty,
		svc.UseCustomColor,svc.Color as StatusColor
		from @StatusViewColumn svc 
		left join 
		(SELECT X.ProcessStatusID as StatusID,X.Status,COUNT(X.StaffID) Count
		 FROM 
		(
		select s.StaffID,st.Value Status,s.ProcessStatusID from Staff s
	left join (select LookupID,Value from Lookup where Class='ProcessStatus') st
	on s.ProcessStatusID=st.LookupID 
	where 1=1 
	and (@Name IS NULL OR (ISNULL(s.Firstname+' ','')+ISNULL(s.Surname,'')) like '%'+ @Name + '%')
		) X 
		WHERE X.ProcessStatusID !=0 
		Group By X.ProcessStatusID,X.Status) y
		on svc.StatusID= y.StatusID
		order by svc.Position
END
GO