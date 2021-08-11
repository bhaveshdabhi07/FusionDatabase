SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO







CREATE FUNCTION [dbo].[fn_GetTotalHoursByBusinessUnit](@BusinessUnit Int, @StaffId INT,@Type Int)
	RETURNS FLOAT
AS 
BEGIN 

DECLARE @TOTALHOURS FLOAT
DECLARE @HOURSWORKED FLOAT

if(@Type=0)
begin
--Total Hours
SET @TOTALHOURS=
		(select  ISNULL(Sum(ss.TotalHours),0) as Hours from shift_staff ss inner join Shift_Planner_Details sp on ss.ShiftID = sp.ShiftID 
			    join ShiftType st on sp.ShiftType = st.ShiftTypeID
				Join Lookup ld on ld.LookupId=st.DivisionID
				where st.BusinessUnit=@BusinessUnit and ss.StaffID =@StaffId
				group by st.BusinessUnit
				)
end
if(@Type =1)
begin
--Saturday hours
SET @TOTALHOURS=(select  [dbo].[fn_CalculateShiftHours]('Saturday',ISNULL(Sum(ss.TotalHours),0)) as Hours from shift_staff ss inner join Shift_Planner_Details sp on ss.ShiftID = sp.ShiftID 
			    join ShiftType st on sp.ShiftType = st.ShiftTypeID
				Join Lookup ld on ld.LookupId=st.DivisionID 
			  where st.BusinessUnit=@BusinessUnit and ss.StaffID =@StaffId and DATENAME(WEEKDAY,sp.StartDate) = 'Saturday')
			
end

if(@Type =2)
begin
--Sunday hours
set @TOTALHOURS=(select   [dbo].[fn_CalculateShiftHours]('Sunday',ISNULL(Sum(ss.TotalHours),0)) as Hours from shift_staff ss inner join Shift_Planner_Details sp on ss.ShiftID = sp.ShiftID 
			    join ShiftType st on sp.ShiftType = st.ShiftTypeID
				Join Lookup ld on ld.LookupId=st.DivisionID 
		    	where DATENAME(WEEKDAY,sp.StartDate) = 'Sunday'
				and st.BusinessUnit =@BusinessUnit and ss.StaffID =@StaffId
				group by ld.LookupID)
end
if(@Type =3)
begin
--Required Hours
set @TOTALHOURS=

(select sum(CAST(ISNULL((DATEDIFF(hour,CAST(sp.StartDate as TIME),CAST(sp.EndDate as TIME)) - ISNULL(st.BreakTime,0)),0) as FLOAT))as Hours
	from shift_staff ss inner join Shift_Planner_Details sp on ss.ShiftID = sp.ShiftID
	inner join ShiftType st on  sp.ShiftType = st.ShiftTypeID
	Join Lookup ld on ld.LookupId=st.DivisionID 
	and st.BusinessUnit =@BusinessUnit and ss.StaffID=@StaffId
	group by ld.LookupID)
end

if(@Type =4)
begin
--Night shift
set @TOTALHOURS=
(select  [dbo].[fn_CalculateShiftHours]('Night Shift',CAST(sum(DateDiff(hour,Cast('18:00' as time),cast(ss.EndDate as time))) as Float)) as Hours
	 from shift_staff  ss  inner join Shift_Planner_Details sp on ss.ShiftID = sp.ShiftID 
	inner join ShiftType st on  sp.ShiftType = st.ShiftTypeID
	Join Lookup ld on ld.LookupId=st.DivisionID 
	where CAST(ss.EndDate as Time) > CAST('18:00' as time)
	and st.BusinessUnit =@BusinessUnit and ss.StaffID=@StaffId
	group by ld.LookupID)
end

if(@Type=5)
begin
-- Public Holiday
set @TOTALHOURS=
(select  [dbo].[fn_CalculateShiftHours]('Holiday',ISNULL(SUM(TotalHours),0)) as Hours from Shift_Staff ss
 inner join Shift_Planner_Details sp on ss.ShiftID = sp.ShiftID  
 inner join ShiftType st on  sp.ShiftType = st.ShiftTypeID
Join Lookup ld on ld.LookupId=st.DivisionID 
  where ss.ShiftID = sp.ShiftID and CAST(sp.StartDate as Date) 
  IN (select Date from PublicHoliday where isnull(thisYear,0) = 1 AND isnull(IsWorkDay,0) = 0)
  and st.BusinessUnit =@BusinessUnit and ss.StaffID =@StaffId
  group by ld.LookupID)
end

if(@Type=6)
begin
--Over time
set @TOTALHOURS=
(select [dbo].[fn_CalculateShiftHours]('OverTime',sum(dbo.[fn_GetShiftOvertime](sp.ShiftID,sp.StartDate,sp.EndDate,st.BreakTime,ss.StaffID))) as Hours
				 from Shift_Planner_Details sp inner join ShiftType st on sp.shifttype=st.ShiftTypeID
				 Join Lookup ld on ld.LookupId=st.DivisionID 
				 Join Shift_Staff ss on ss.ShiftID = sp.ShiftID
				 where st.BusinessUnit =@BusinessUnit 
				 group by ld.LookupID)
end
if(@Type=7)
begin
--Total Hours
SET @TOTALHOURS=
		(select  ISNULL(Sum(ss.TA_TotalHours),0) as Hours from shift_staff ss inner join Shift_Planner_Details sp on ss.ShiftID = sp.ShiftID 
			    join ShiftType st on sp.ShiftType = st.ShiftTypeID
				Join Lookup ld on ld.LookupId=st.DivisionID
				where st.BusinessUnit=@BusinessUnit and ss.StaffID =@StaffId
				group by st.BusinessUnit
				)
end
RETURN @TOTALHOURS

END
GO