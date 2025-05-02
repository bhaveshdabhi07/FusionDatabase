SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_SickLeave_Note_Weekend_Check]
(
	@StaffID int,
	@LeaveStartDate datetime,
	@LeaveEndDate datetime
)
AS
/***************************************************************************
Created by        :    
Created date      :    
Last modified by  :     Mubin Saiyed
Last modified     :     2025/05/02
Comments		  :		Removed Old Sat,Sun and public Holiday condition
						and made new condition for Mon & Fri and consecutive
					    day more than 2
***************************************************************************/
DECLARE @CountryID int = (Select LD.CountryID From LeaveProfileDetails LD Left Join Staff S ON LD.LeavedefaultID = S.LeaveProfileID where StaffID = @StaffID)
DECLARE @RequiresSickNote bit = 0

DECLARE @CountryName varchar(max) = (Select Value From Lookup where LookupID = @CountryID)

DECLARE @Call as table
(
	Datestamp date,
	SickNote bit
)
Declare @CallStartDate datetime=@LeaveStartDate
Declare @CallEndDate datetime=DateAdd(Day,1,@LeaveEndDate)
WHILE (@CallStartDate < @CallEndDate)
BEGIN
	Insert into @Call (Datestamp, SickNote)
	Select
	@LeaveStartDate,
	CASE 
		WHEN DateName(dw,@CallStartDate) IN ('Monday','Friday') 
		THEN 1 
		ELSE 0 
	END
	SET @CallStartDate =DateAdd(Day,1,@CallStartDate)
END

--More than 2 days
IF (DATEDIFF(day,@LeaveStartDate,@LeaveEndDate) >= 2)
BEGIN
Set @RequiresSickNote = 1
END

--if any of the day range is having SickNote enforcment
IF ((Select Count(SickNote) From @Call where SickNote=1)=1)
BEGIN
Set @RequiresSickNote = 1
END

--Only Apply to South Africa
IF (@CountryName <> 'South Africa')
BEGIN
Set @RequiresSickNote = 0
END

Select @RequiresSickNote as [RequiresSickNote]
GO