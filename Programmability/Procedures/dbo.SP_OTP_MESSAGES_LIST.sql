SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_OTP_MESSAGES_LIST](
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@StaffName as Nvarchar(max),
	@Module as Nvarchar(max),
	@Status as Nvarchar(max),
	@CellNumber as Nvarchar(max),
	@FromDate as Datetime,
	@ToDate as Datetime
 )
 AS
 BEGIN
--Created by : BHAVESH DABHI
--Created date : 2021/07/14
--Modified by : Hemendra Vanpariya
--Last modified : 2025/10/15
--Comments    : Resolved Staff name not binding issue

	Declare @OTPCOUNT INT
	--Count Query
	select @OTPCOUNT=COUNT(p.OTPID) from OTP_Messages p
	Left Join Users U ON P.UserID = U.USerID
    Left Join Staff S ON U.StaffID = S.StaffID
	where (@StaffName IS NULL OR (ISNULL(s.Firstname+' ','')+ISNULL(s.Surname,'')) like '%'+ @StaffName + '%')
	and (@FromDate IS NULL OR CAST(p.DateSent as date) >= CAST(@FromDate as date))
	and (@ToDate IS NULL OR CAST(p.DateSent as date) <= CAST(@ToDate as date))
	and (@Module is null or ISNULL(p.Module,'') like '%'+ @Module + '%') 
	and (@Status is null or ISNULL(p.Status,'') like '%'+ @Status + '%')
	and (@CellNumber is null or ISNULL(p.CellNumber,'') like '%'+ @CellNumber + '%')

	--SP
	select @OTPCOUNT [RowCount],p.OTPID,p.Module,p.DocID,(CASE WHEN p.Module = 'OnboardDoc' THEN sd.Firstname + ' ' + sd.Surname ELSE s.Firstname + ' ' + s.Surname END) as DocName,
	p.Status,p.OTP,p.OTPMessage,p.TempID,d.DocumentName as TempName,p.DateSent,p.DateValidated,
	p.CellNumber
	from OTP_Messages p
	Left Join Users U ON P.UserID = U.USerID
    Left Join Staff S ON U.StaffID = S.StaffID
	left join Onboarding ob on p.DocID = ob.OnboardingID
	left join StaffDetails sd on ob.StaffDetailID = sd.StaffDetailsID
	left join Documents d on p.TempID=d.DocumentID
	where (@StaffName IS NULL OR (ISNULL(s.Firstname+' ','')+ISNULL(s.Surname,'')) like '%'+ @StaffName + '%')
	and (@FromDate IS NULL OR CAST(p.DateSent as date) >= CAST(@FromDate as date))
	and (@ToDate IS NULL OR CAST(p.DateSent as date) <= CAST(@ToDate as date))
	and (@Module is null or ISNULL(p.Module,'') like '%'+ @Module + '%') 
	and (@Status is null or ISNULL(p.Status,'') like '%'+ @Status + '%')
	and (@CellNumber is null or ISNULL(p.CellNumber,'') like '%'+ @CellNumber + '%')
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
	CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
				THEN p.CellNumber END ASC,
		  CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
				THEN p.CellNumber END DESC,
	CASE WHEN @SortBy = 0
				THEN p.OTPID END DESC
	OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
END
GO