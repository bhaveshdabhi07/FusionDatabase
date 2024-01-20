SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_ALL_DUPLICATE_STAFF](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@StaffDetailID as int
)
AS 
Begin
--Created by : BHAVESH DABHI
--Created date : 2024/01/20
--Modified by : 
--Last modified :
--Comments    : 
Declare @Count int=0
DECLARE @StaffName as varchar(100)
DECLARE @Email as varchar(50)
DECLARE @IDNumber as varchar(50)

select @StaffName = (Firstname + ' ' + Surname),@Email = EmailAddress,@IDNumber = IDNumber from StaffDetails where StaffDetailsID = @StaffDetailID

select @Count=COUNT(stf.StaffID) from Staff stf
where ((stf.Firstname + ' ' + stf.Surname) = @StaffName OR stf.Email = @Email OR stf.IDNum = @IDNumber) AND stf.isActive = 1 

select @Count AS 'RowCount',stf.StaffID,(stf.Firstname + ' ' + stf.Surname) as StaffName,
stf.IDNum as IDNumber, stf.Email,stf.Cell as CellNo
from Staff stf
where (stf.Firstname + ' ' + stf.Surname) = @StaffName OR stf.Email = @Email OR stf.IDNum = @IDNumber
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN (stf.Firstname + ' ' + stf.Surname) END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN (stf.Firstname + ' ' + stf.Surname) END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN stf.Email END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN stf.Email END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN stf.IDNum END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN stf.IDNum END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN stf.Cell END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN stf.Cell END DESC,
		CASE WHEN @SortBy = 0 
            THEN (stf.Firstname + ' ' + stf.Surname) END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO