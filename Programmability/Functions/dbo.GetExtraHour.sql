SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Function [dbo].[GetExtraHour](@StartDate datetime,@TimeToExpiry decimal,@ExpiryType int)
returns bit as
Begin
Declare @DateDiff DateTime
Declare @TempAdded int=0

if(ISNULL(@TimeToExpiry,0) = 0)
Begin
	return 0
End

set @DateDiff= DATEADD(HOUR, 
(CASE @ExpiryType  
         WHEN 1 
		 THEN @TimeToExpiry   
         ELSE @TimeToExpiry * 24  
      END)
, 
@StartDate)

if(DATENAME(dw,@DateDiff) = 'Saturday')
Begin
set @TempAdded=2
set @DateDiff=DATEADD(DAY, 2, @DateDiff)
End
if(DATENAME(dw,@DateDiff) = 'Sunday')
Begin
set @TempAdded=1
set @DateDiff=DATEADD(DAY, 1, @DateDiff)
End

Declare @ExtraHours int=0
if(@StartDate <= @DateDiff)
Begin
if(DATENAME(dw,@StartDate) = 'Saturday' or DATENAME(dw,@StartDate) = 'Sunday')
Begin
if (DATEPART(HOUR,@StartDate) = 0 and DATEADD(DAY, 1, @StartDate) < @DateDiff)
Begin
set @ExtraHours += 24;
End
if (DATEPART(HOUR,@StartDate) = 0 and DATEADD(DAY, 1, @StartDate) > @DateDiff)
Begin
   set @ExtraHours += 24;
End
if (DATEPART(HOUR,@StartDate) != 0 and DATEADD(DAY, 1, @StartDate) < @DateDiff)
Begin
set @ExtraHours += (24 - DATEPART(HOUR,@StartDate));
End

if (DATEPART(HOUR,@StartDate) != 0 and DATEADD(DAY, 1, @StartDate) > @DateDiff)
Begin
set @ExtraHours += DATEPART(HOUR,@DateDiff) - DATEPART(HOUR,@StartDate);
End
End
End

set @DateDiff=DATEADD(HOUR, @ExtraHours, @DateDiff)
if(@TempAdded != 0)
Begin
set @DateDiff=DATEADD(DAY, -@TempAdded, @DateDiff)
End
if(@DateDiff<= GETDATE())
Begin
return 1
End
return 0
End
GO