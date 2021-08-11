SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



 CREATE Procedure [dbo].[SP_OTP_MESSAGES_LIST](
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max)
 )
 AS
 BEGIN
--Created by : BHAVESH DABHI
--Created date : 2021/07/14
--Modified by : 
--Last modified : 
--Comments    : 

	Declare @OTPCOUNT INT
	--Count Query
	select @OTPCOUNT=COUNT(OTPID) from OTP_Messages

	--SP
	select @OTPCOUNT [RowCount],p.OTPID,p.Module,p.DocID,s.Firstname + ' ' + s.Surname as DocName,
	p.Status,p.OTP,p.OTPMessage,p.TempID,d.DocumentName as TempName,p.DateSent,p.DateValidated
	from OTP_Messages p
	left join Staff s on p.DocID = s.StaffID
	left join Documents d on p.TempID=d.DocumentID
	order by
	CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
				THEN p.Module END ASC,
		  CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
				THEN p.Module END DESC,
	CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
				THEN s.Firstname END ASC,
		  CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
				THEN s.Firstname END DESC,
	CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
				THEN p.Status END ASC,
		  CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
				THEN p.Status END DESC,
	CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
				THEN d.DocumentName END ASC,
		  CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
				THEN d.DocumentName END DESC,
	CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
				THEN p.OTP END ASC,
		  CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
				THEN p.OTP END DESC,
	CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
				THEN p.DateSent END ASC,
		  CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
				THEN p.DateSent END DESC,
	CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
				THEN p.DateValidated END ASC,
		  CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
				THEN p.DateValidated END DESC,
	CASE WHEN @SortBy = 0
				THEN p.OTPID END DESC
	OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
END
GO