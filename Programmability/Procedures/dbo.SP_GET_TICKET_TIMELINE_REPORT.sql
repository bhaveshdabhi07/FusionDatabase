SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
      
CREATE PROCEDURE [dbo].[SP_GET_TICKET_TIMELINE_REPORT]      
@Divisions nvarchar(max),      
@BusinessUnit nvarchar(max),      
@AssignedTo nvarchar(max),      
@EntityID int,      
@TicketNo varchar(max)      
AS      
/************************************************************************************      
Created By  : Bhavesh Dabhi      
Created On  : 2020/08/21      
Modified By  : Bhavesh Dabhi      
Modified On  : 2020/08/21  s    
Comments  : resolved the status issue      
************************************************************************************/      
      
      
WITH CTE AS(      
    SELECT rownum = ROW_NUMBER() OVER(ORDER BY tsl.Date),      
    tsl.tStatus, tsl.CurrentStatus,tsl.Date,tsl.TicketID   ,s.JobDepartment    
 FROM ticketStatus_log tsl      
 join Tickets t on tsl.TicketID =t.ticketID      
 left join Users u on t.userID = u.UserID      
 left join Staff s on u.StaffID = s.StaffID      
 where       
 (@Divisions IS NULL OR (CharIndex(',' + convert(varchar, t.DivID) +',' ,  ',' + @Divisions + ',') > 0)) AND      
 (@EntityID IS NULL or tsl.entityid = @EntityID ) AND  
 (@BusinessUnit IS NULL OR (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)) AND      
 (@AssignedTo IS NULL OR (CharIndex(',' + convert(varchar, s.StaffID) +',' ,  ',' + @AssignedTo + ',') > 0)) AND      
 (@TicketNo IS NULL OR t.ticketID LIKE '%' + @TicketNo + '%')      
)      
SELECT      
CTE.TicketID,      
CTE.CurrentStatus,      
nex.CurrentStatus as NextStatus,      
    CTE.Date,      
     (CASE WHEN CTE.tStatus = '-' AND nex.Date IS NULL THEN GETDATE() ELSE nex.Date END) NextDate,      
 convert(varchar(5),CEILING(DateDiff(s, CTE.Date,  (CASE WHEN CTE.tStatus = '-' AND nex.Date IS NULL THEN GETDATE() ELSE nex.Date END))/3600))+ ':'      
 + convert(varchar(5),CEILING(DateDiff(s, CTE.Date,  (CASE WHEN CTE.tStatus = '-' AND nex.Date IS NULL THEN GETDATE() ELSE nex.Date END))%3600/60)) +':'       
 + convert(varchar(5),CEILING(DateDiff(s, CTE.Date,  (CASE WHEN CTE.tStatus = '-' AND nex.Date IS NULL THEN GETDATE() ELSE nex.Date END))%60)) as TimeDiff      
FROM CTE      
LEFT JOIN CTE nex ON nex.rownum = CTE.rownum + 1 AND nex.TicketID = CTE.TicketID      
where       
((CTE.tStatus = '-' AND nex.Date IS NULL) OR nex.Date IS NOT NULL)      
AND ISNULL(CTE.CurrentStatus,'') != '-'      
AND ISNULL(nex.CurrentStatus,'') != '-'
GO