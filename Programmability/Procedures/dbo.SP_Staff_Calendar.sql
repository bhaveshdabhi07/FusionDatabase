SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create procedure [dbo].[SP_Staff_Calendar]
(
@StartDate datetime,
@EndDate datetime,
@StaffIDs nvarchar
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2022/02/05
Last modified by  :     
Last modified     :     
Note			  :	   

***************************************************************************/
BEGIN
Declare @UDTAble Table
(
	[id] [int] NULL,
	[title] [varchar](max) NULL,
	[StartDate] [datetime] NULL,
	[EnDate] [datetime] NULL,
	[StaffName] [varchar](max) NULL,
	[StafPicture] [varchar](max) NULL,
	[backgroundColor] [varchar](max) NULL,
	[textColor] [varchar](max) NULL,
	[Status] [varchar](max) NULL,
	[Description] [varchar](max) NULL,
	[Subject] [varchar](max) NULL
)

	insert into @UDTAble 
	SELECT
		 SC.StaffCalendarID AS id, 
		  '' as title, 
           sc.StartDate as StartDate,
		   sc.EndDate as EnDate,
		   (USR.FirstName +' '+USR.Surname) as StaffName,
		   STF.StaffPicture as StaffName,
			SCT.Colour as backgroundColor,
			'#fffff' as textColor,
			 SCST.Value AS [Status], 
				  SC.Description Notes,
				  '' Subject
      FROM StaffCalendar AS SC
	  LEFT JOIN Lookup SCT ON SC.StaffCalendarTypeID =SCT.LookupID
	  LEFT JOIN Staff STF ON SC.StaffID = STF.StaffID
	  LEFT JOIN Users USR ON STF.StaffID = USR.UserID
	  LEFT JOIN Lookup SCST ON SC.StaffCalendarStatusID =SCST.LookupID
	  WHERE  (isnull(@StaffIDs,'') != '' or CharIndex(',' + convert(varchar,SC.StaffID) +',' ,  ',' + @StaffIDs + ',') > 0) 
	  AND CAST(SC.StartDate as date) >= CAST(@StartDate as date) 
	  AND CAST(SC.EndDate as date) <= CAST(@EndDate as date)

select * FROM  @UDTAble
END
GO