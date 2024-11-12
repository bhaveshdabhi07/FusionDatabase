SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetPOSCashupist]
(
	@Start AS INT,
	@Length AS INT,
	@DivisionId AS INT,
	@UserId AS INT,
	@FromDate AS DATE,
	@ToDate AS DATE,
	@CashupIds AS NVARCHAR(MAX)
)
AS
BEGIN
	SELECT * FROM (
		SELECT ROW_NUMBER() OVER (ORDER BY [Date] DESC) [RowNumber], * FROM (
			SELECT	DISTINCT AC.CashupID, AC.CashupDate AS [Date], U.[User], LDiv.[Value] AS [Division], AC.[Status], SP.[StaffPicture] as UserPic,
					dbo.fnFormatNumber(SUM(ISNULL([C].[System Cash], 0))) AS [SystemCash], dbo.fnFormatNumber(SUM(ISNULL([CC].[System CC], 0))) AS [SystemCC],
					dbo.fnFormatNumber(SUM(ISNULL([EFT].[System EFT], 0))) AS [SystemEFT],dbo.fnFormatNumber(ISNULL(AC.Cash, 0)) AS [ActualCash],
					dbo.fnFormatNumber(ISNULL(AC.CreditCard, 0)) AS [ActualCC], dbo.fnFormatNumber(ISNULL(AC.EFT, 0)) AS [ActualEFT],
					dbo.fnFormatNumber(ISNULL(AC.Disburcement, 0)) AS [TotalDisbursements], dbo.fnFormatNumber(ISNULL(AC.Suppliers, 0)) AS [TotalSuppliers],
					dbo.fnFormatNumber(ISNULL(AC.StaffLoan, 0)) AS [TotalStaffLoans], dbo.fnFormatNumber(ISNULL(AC.cFloat, 0)) AS [TotalFloat],
					dbo.fnFormatNumber(SUM(ISNULL([C].[System Cash], 0)) - ISNULL(AC.Cash, 0) - ISNULL(AC.Disburcement, 0) - ISNULL(AC.Suppliers, 0) - ISNULL(AC.StaffLoan, 0)) AS [CashVariance],
					dbo.fnFormatNumber(SUM(ISNULL([CC].[System CC], 0)) - ISNULL(AC.CreditCard, 0)) AS [CreditCardVariance],
					dbo.fnFormatNumber(SUM(ISNULL([EFT].[System EFT], 0)) - ISNULL(AC.EFT, 0)) AS [EFTVariance]

			FROM AccCashup AC
	
			LEFT JOIN (SELECT DM.CreatedBy, DM.DateCompleted, SUM(ISNULL([DD].[Total Incl. VAT], 0)) AS [System Cash]
					   FROM DEBTOR_MASTER DM
					   LEFT JOIN (SELECT DocID, SUM(PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(Tax, 0) / 100 + 1)) AS [Total Incl. VAT]
								  FROM DEBTOR_DETAIL
								  GROUP BY DocID) DD ON DD.DocID = DM.DocID
					   WHERE DM.DocType LIKE 'Payment Receipt' AND DM.PaymentTypeID = (SELECT TOP 1 LookupID 
																					   FROM Lookup
																					   WHERE Class LIKE 'PaymentType' AND Value LIKE 'Cash')
					   GROUP BY DM.CreatedBy, DM.DateCompleted) C ON CONVERT(VARCHAR, C.DateCompleted, 111) = CONVERT(VARCHAR, AC.CashupDate, 111) AND C.CreatedBy = AC.UserID
	
			LEFT JOIN (SELECT DM.CreatedBy, DM.DateCompleted, SUM(ISNULL([DD].[Total Incl. VAT], 0)) AS [System CC]
					   FROM DEBTOR_MASTER DM
					   LEFT JOIN (SELECT DocID, SUM(PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(Tax, 0) / 100 + 1)) AS [Total Incl. VAT]
					   FROM DEBTOR_DETAIL
					   GROUP BY DocID) DD ON DD.DocID = DM.DocID
					   WHERE DM.DocType LIKE 'Payment Receipt' AND DM.PaymentTypeID = (SELECT TOP 1 LookupID
																					   FROM Lookup
																					   WHERE Class LIKE 'PaymentType' AND Value LIKE 'Credit Card')
					   GROUP BY DM.CreatedBy, DM.DateCompleted) CC ON CONVERT(VARCHAR, CC.DateCompleted, 111) = CONVERT(VARCHAR, AC.CashupDate, 111) AND CC.CreatedBy = AC.UserID
	
			LEFT JOIN (SELECT DM.CreatedBy, DM.DateCompleted, SUM(ISNULL([DD].[Total Incl. VAT], 0)) AS [System EFT]
					   FROM DEBTOR_MASTER DM
					   LEFT JOIN (SELECT DocID, SUM(PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(Tax, 0) / 100 + 1)) AS [Total Incl. VAT]
					   FROM DEBTOR_DETAIL
					   GROUP BY DocID) DD ON DD.DocID = DM.DocID
					   WHERE DM.DocType LIKE 'Payment Receipt' AND DM.PaymentTypeID = (SELECT TOP 1 LookupID
																					   FROM Lookup
																					   WHERE Class LIKE 'PaymentType' AND Value LIKE 'EFT')
					   GROUP BY DM.CreatedBy, DM.DateCompleted) EFT	ON CONVERT(VARCHAR, EFT.DateCompleted, 111) = CONVERT(VARCHAR, AC.CashupDate, 111) AND EFT.CreatedBy = AC.UserID
	
			LEFT JOIN (SELECT UserID, StaffID, ISNULL(FirstName, '') + ' ' + ISNULL(Surname, '') AS [User]
								FROM Users) U ON U.UserID = AC.UserID

			LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) SP ON U.StaffID = SP.StaffID
	
			LEFT JOIN Lookup LDiv ON LDiv.LookupID = AC.DivisionID

			WHERE	(AC.DivisionID = @DivisionId OR @DivisionId IS NULL) AND
					(AC.UserID = @UserId OR @UserId IS NULL) AND
					(CONVERT(DATE, AC.CashupDate) >= @FromDate OR @FromDate IS NULL) AND
					(CONVERT(DATE, AC.CashupDate) <= @ToDate OR @ToDate IS NULL) AND
					(@CashupIds = '0' OR  CharIndex(',' + convert(varchar,AC.CashupID) +',' ,  ',' + @CashupIds + ',') > 0)

			GROUP BY	AC.CashupID, AC.CashupDate, U.[User],SP.StaffPicture, LDiv.[Value], AC.[Status], AC.Cash, AC.CreditCard, AC.Disburcement, AC.cFloat, AC.EFT,
						AC.Suppliers, AC.StaffLoan
		)A
	)B
	WHERE RowNumber > @Start AND (RowNumber <= (@length+@Start) OR @Length = -1)

	SELECT COUNT(CashupID) FROM (
		SELECT	DISTINCT AC.CashupID, AC.CashupDate AS [Date], U.[User], LDiv.[Value] AS [Division], AC.[Status], SP.[StaffPicture] as UserPic,
				dbo.fnFormatNumber(SUM(ISNULL([C].[System Cash], 0))) AS [System Cash], dbo.fnFormatNumber(SUM(ISNULL([CC].[System CC], 0))) AS [System CC],
				dbo.fnFormatNumber(SUM(ISNULL([EFT].[System EFT], 0))) AS [System EFT],dbo.fnFormatNumber(ISNULL(AC.Cash, 0)) AS [Actual Cash],
				dbo.fnFormatNumber(ISNULL(AC.CreditCard, 0)) AS [Actual CC], dbo.fnFormatNumber(ISNULL(AC.EFT, 0)) AS [Actual EFT],
				dbo.fnFormatNumber(ISNULL(AC.Disburcement, 0)) AS [Total Disbursements], dbo.fnFormatNumber(ISNULL(AC.Suppliers, 0)) AS [Total Suppliers],
				dbo.fnFormatNumber(ISNULL(AC.StaffLoan, 0)) AS [Total Staff Loans], dbo.fnFormatNumber(ISNULL(AC.cFloat, 0)) AS [Total Float],
				dbo.fnFormatNumber(SUM(ISNULL([C].[System Cash], 0)) - ISNULL(AC.Cash, 0) - ISNULL(AC.Disburcement, 0) - ISNULL(AC.Suppliers, 0) - ISNULL(AC.StaffLoan, 0)) AS [Cash Variance],
				dbo.fnFormatNumber(SUM(ISNULL([CC].[System CC], 0)) - ISNULL(AC.CreditCard, 0)) AS [Credit Card Variance],
				dbo.fnFormatNumber(SUM(ISNULL([EFT].[System EFT], 0)) - ISNULL(AC.EFT, 0)) AS [EFT Variance]

		FROM AccCashup AC
	
		LEFT JOIN (SELECT DM.CreatedBy, DM.DateCompleted, SUM(ISNULL([DD].[Total Incl. VAT], 0)) AS [System Cash]
					FROM DEBTOR_MASTER DM
					LEFT JOIN (SELECT DocID, SUM(PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(Tax, 0) / 100 + 1)) AS [Total Incl. VAT]
								FROM DEBTOR_DETAIL
								GROUP BY DocID) DD ON DD.DocID = DM.DocID
					WHERE DM.DocType LIKE 'Payment Receipt' AND DM.PaymentTypeID = (SELECT TOP 1 LookupID 
																					FROM Lookup
																					WHERE Class LIKE 'PaymentType' AND Value LIKE 'Cash')
					GROUP BY DM.CreatedBy, DM.DateCompleted) C ON CONVERT(VARCHAR, C.DateCompleted, 111) = CONVERT(VARCHAR, AC.CashupDate, 111) AND C.CreatedBy = AC.UserID
	
		LEFT JOIN (SELECT DM.CreatedBy, DM.DateCompleted, SUM(ISNULL([DD].[Total Incl. VAT], 0)) AS [System CC]
					FROM DEBTOR_MASTER DM
					LEFT JOIN (SELECT DocID, SUM(PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(Tax, 0) / 100 + 1)) AS [Total Incl. VAT]
					FROM DEBTOR_DETAIL
					GROUP BY DocID) DD ON DD.DocID = DM.DocID
					WHERE DM.DocType LIKE 'Payment Receipt' AND DM.PaymentTypeID = (SELECT TOP 1 LookupID
																					FROM Lookup
																					WHERE Class LIKE 'PaymentType' AND Value LIKE 'Credit Card')
					GROUP BY DM.CreatedBy, DM.DateCompleted) CC ON CONVERT(VARCHAR, CC.DateCompleted, 111) = CONVERT(VARCHAR, AC.CashupDate, 111) AND CC.CreatedBy = AC.UserID
	
		LEFT JOIN (SELECT DM.CreatedBy, DM.DateCompleted, SUM(ISNULL([DD].[Total Incl. VAT], 0)) AS [System EFT]
					FROM DEBTOR_MASTER DM
					LEFT JOIN (SELECT DocID, SUM(PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(Tax, 0) / 100 + 1)) AS [Total Incl. VAT]
					FROM DEBTOR_DETAIL
					GROUP BY DocID) DD ON DD.DocID = DM.DocID
					WHERE DM.DocType LIKE 'Payment Receipt' AND DM.PaymentTypeID = (SELECT TOP 1 LookupID
																					FROM Lookup
																					WHERE Class LIKE 'PaymentType' AND Value LIKE 'EFT')
					GROUP BY DM.CreatedBy, DM.DateCompleted) EFT	ON CONVERT(VARCHAR, EFT.DateCompleted, 111) = CONVERT(VARCHAR, AC.CashupDate, 111) AND EFT.CreatedBy = AC.UserID
	
		LEFT JOIN (SELECT UserID, StaffID, ISNULL(FirstName, '') + ' ' + ISNULL(Surname, '') AS [User]
					FROM Users) U ON U.UserID = AC.UserID

		LEFT JOIN (Select StaffID, FirstName, Surname, StaffPicture From Staff) SP ON U.StaffID = SP.StaffID
	
		LEFT JOIN Lookup LDiv ON LDiv.LookupID = AC.DivisionID

		WHERE	(AC.DivisionID = @DivisionId OR @DivisionId IS NULL) AND
				(AC.UserID = @UserId OR @UserId IS NULL) AND
				(CONVERT(DATE, AC.CashupDate) >= @FromDate OR @FromDate IS NULL) AND
				(CONVERT(DATE, AC.CashupDate) <= @ToDate OR @ToDate IS NULL) AND
				(@CashupIds = '0' OR  CharIndex(',' + convert(varchar,AC.CashupID) +',' ,  ',' + @CashupIds + ',') > 0)

		GROUP BY	AC.CashupID, AC.CashupDate, U.[User],SP.StaffPicture, LDiv.[Value], AC.[Status], AC.Cash, AC.CreditCard, AC.Disburcement, AC.cFloat, AC.EFT,
					AC.Suppliers, AC.StaffLoan
	)A
END
GO