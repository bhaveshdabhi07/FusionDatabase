SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_PayRoll_List]
(
	@Start AS INT,
	@Length AS INT,
	@SortColumn AS INT,
	@SortDir AS NVARCHAR(10),
	@BusinessUnitId AS INT,
	@DivisionID AS INT,
	@StaffID AS INT,
	@FromDate AS DATE,
	@ToDate AS DATE,
	@DocIdArray AS VARCHAR(MAX)
)
AS
BEGIN
	SELECT * 
	FROM(
		SELECT ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.[Division] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.[Division] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.[BusinessUnit] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.[BusinessUnit] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.[StaffName] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.[StaffName] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.DocStatus END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.DocStatus END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.DateCreated END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.DateCreated END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.DatePaid END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.DatePaid END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.PeriodType END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.PeriodType END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN [GrossEarnings] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN [GrossEarnings] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN [EmployeeDeduction] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN [EmployeeDeduction] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN [CompanyContribution] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN [CompanyContribution] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN [NetPay] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN [NetPay] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN [StaffName] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN [StaffName] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN [StaffNum] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN [StaffNum] END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN [StaffID] END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN [StaffID] END desc
									  ) AS 'RowNumber',  * 
		FROM(
			SELECT	
			--ROW_NUMBER() OVER (ORDER BY A.[StaffName]
			--							--CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN A.[Division] END,
			--							--CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN A.[Division] END desc,
			--							--CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN A.[StaffName] END,
			--							--CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN A.[StaffName] END desc,
			--							--CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN A.DocStatus END,
			--							--CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN A.DocStatus END desc,
			--							--CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN A.DateCreated END,
			--							--CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN A.DateCreated END desc,
			--							--CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN A.DatePaid END,
			--							--CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN A.DatePaid END desc,
			--							--CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN A.PeriodType END,
			--							--CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN A.PeriodType END desc,
			--							--CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN [GrossEarnings] END,
			--							--CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN [GrossEarnings] END desc,
			--							--CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN [EmployeeDeduction] END,
			--							--CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN [EmployeeDeduction] END desc,
			--							--CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN [CompanyContribution] END,
			--							--CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN [CompanyContribution] END desc,
			--							--CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN [NetPay] END,
			--							--CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN [NetPay] END desc
			--						  ) AS 'RowNumber', 
									  A.DocID, A.[Division], A.[BusinessUnit], A.[StaffName],A.StaffNum,A.StaffID, A.DocStatus, A.DateCreated, A.DatePaid, 
					A.PeriodType, SUM(A.[GrossEarnings]) [GrossEarnings], SUM([EmployeeDeduction]) [EmployeeDeduction], SUM([CompanyContribution]) [CompanyContribution],
					(SUM(A.[GrossEarnings]) - SUM([EmployeeDeduction])) [NetPay]
			FROM(
				Select	AP.DocID, DIV.Value [Division], BU.Value [BusinessUnit], S.Firstname + ' ' + S.Surname [StaffName],S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType,
						SUM(ISNULL(PE.Amount,0)) [GrossEarnings], 0 [EmployeeDeduction], 0 [CompanyContribution]

				FROM AccPayroll AP
				LEFT JOIN [Lookup] DIV ON AP.DivisionID = DIV.LookupId
				LEFT JOIn Staff S ON AP.StaffID = S.StaffID
				LEFT JOIN [Lookup] BU ON S.JobDepartment = BU.LookupID
				LEFT JOIN AccPayrollEarnings PE ON AP.DocID = PE.DocID

				WHERE	(S.JobDepartment = @BusinessUnitId OR @BusinessUnitId IS NULL) AND (AP.DivisionID = @DivisionID OR @DivisionID IS NULL) AND
						(AP.StaffID = @StaffID OR @StaffID IS NULL) AND (CONVERT(DATE,AP.DatePaid) >= @FromDate OR @FromDate IS NULL) AND
						(CONVERT(DATE,AP.DatePaid) <= @ToDate OR @ToDate IS NULL) AND
						(@DocIdArray IS NULL OR  CharIndex(',' + convert(varchar, AP.DocID) +',' ,  ',' + @DocIdArray + ',') > 0)

				GROUP BY AP.DocID, DIV.Value, BU.Value, S.Firstname + ' ' + S.Surname,S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType

				UNION ALL

				Select	AP.DocID, DIV.Value [Division], BU.Value [BusinessUnit], S.Firstname + ' ' + S.Surname [StaffName],S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType,
						0 [GrossEarnings], SUM(ISNULL(PD.Amount,0)) [EmployeeDeduction], 0 [CompanyContribution]

				FROM AccPayroll AP
				LEFT JOIN [Lookup] DIV ON AP.DivisionID = DIV.LookupId
				LEFT JOIn Staff S ON AP.StaffID = S.StaffID
				LEFT JOIN [Lookup] BU ON S.JobDepartment = BU.LookupID
				LEFT JOIN AccPayrollDeductions PD ON AP.DocID = PD.DocID AND PD.IsEmployerDeduction = 0

				WHERE	(S.JobDepartment = @BusinessUnitId OR @BusinessUnitId IS NULL) AND (AP.DivisionID = @DivisionID OR @DivisionID IS NULL) AND
						(AP.StaffID = @StaffID OR @StaffID IS NULL) AND (CONVERT(DATE,AP.DatePaid) >= @FromDate OR @FromDate IS NULL) AND
						(CONVERT(DATE,AP.DatePaid) <= @ToDate OR @ToDate IS NULL) AND
						(@DocIdArray IS NULL OR  CharIndex(',' + convert(varchar, AP.DocID) +',' ,  ',' + @DocIdArray + ',') > 0)

				GROUP BY AP.DocID, DIV.Value, BU.Value, S.Firstname + ' ' + S.Surname,S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType

				UNION ALL

				Select	AP.DocID, DIV.Value [Division], BU.Value [BusinessUnit], S.Firstname + ' ' + S.Surname [StaffName],S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType,
						0 [GrossEarnings], 0 [EmployeeDeduction], SUM(ISNULL(PD.Amount,0)) [CompanyContribution]

				FROM AccPayroll AP
				LEFT JOIN [Lookup] DIV ON AP.DivisionID = DIV.LookupId
				LEFT JOIn Staff S ON AP.StaffID = S.StaffID
				LEFT JOIN [Lookup] BU ON S.JobDepartment = BU.LookupID
				LEFT JOIN AccPayrollDeductions PD ON AP.DocID = PD.DocID AND PD.IsEmployerDeduction = 1

				WHERE	(S.JobDepartment = @BusinessUnitId OR @BusinessUnitId IS NULL) AND (AP.DivisionID = @DivisionID OR @DivisionID IS NULL) AND
						(AP.StaffID = @StaffID OR @StaffID IS NULL) AND (CONVERT(DATE,AP.DatePaid) >= @FromDate OR @FromDate IS NULL) AND
						(CONVERT(DATE,AP.DatePaid) <= @ToDate OR @ToDate IS NULL) AND
						(@DocIdArray IS NULL OR  CharIndex(',' + convert(varchar, AP.DocID) +',' ,  ',' + @DocIdArray + ',') > 0)

				GROUP BY AP.DocID, DIV.Value, BU.Value, S.Firstname + ' ' + S.Surname,S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType
			) A

			GROUP BY A.DocID, A.[Division], A.[BusinessUnit], A.[StaffName],A.StaffNum,A.StaffID, A.DocStatus, A.DateCreated, A.DatePaid, A.PeriodType
		) B
	)C
	
	WHERE C.RowNumber > @Start AND (C.RowNumber <= (@length+@Start) OR @Length = -1)

	SELECT COUNT(B.DocID) 
	FROM(
		SELECT	A.DocID, A.[Division], A.[BusinessUnit], A.[StaffName], A.DocStatus, A.DateCreated, A.DatePaid, 
				A.PeriodType, SUM(A.[GrossEarnings]) [GrossEarnings], SUM([EmployeeDeduction]) [EmployeeDeduction], SUM([CompanyContribution]) [CompanyContribution],
				(SUM(A.[GrossEarnings]) - SUM([EmployeeDeduction])) [NetPay]
		FROM(
			Select	AP.DocID, DIV.Value [Division], BU.Value [BusinessUnit], S.Firstname + ' ' + S.Surname [StaffName],S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType,
					SUM(ISNULL(PE.Amount,0)) [GrossEarnings], 0 [EmployeeDeduction], 0 [CompanyContribution]

			FROM AccPayroll AP
			LEFT JOIN [Lookup] DIV ON AP.DivisionID = DIV.LookupId
			LEFT JOIn Staff S ON AP.StaffID = S.StaffID
			LEFT JOIN [Lookup] BU ON S.JobDepartment = BU.LookupID
			LEFT JOIN AccPayrollEarnings PE ON AP.DocID = PE.DocID

			WHERE	(S.JobDepartment = @BusinessUnitId OR @BusinessUnitId IS NULL) AND (AP.DivisionID = @DivisionID OR @DivisionID IS NULL) AND
					(AP.StaffID = @StaffID OR @StaffID IS NULL) AND (CONVERT(DATE,AP.DatePaid) >= @FromDate OR @FromDate IS NULL) AND
					(CONVERT(DATE,AP.DatePaid) <= @ToDate OR @ToDate IS NULL) AND
					(@DocIdArray IS NULL OR  CharIndex(',' + convert(varchar, AP.DocID) +',' ,  ',' + @DocIdArray + ',') > 0)

			GROUP BY AP.DocID, DIV.Value, BU.Value, S.Firstname + ' ' + S.Surname,S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType

			UNION ALL

			Select	AP.DocID, DIV.Value [Division], BU.Value [BusinessUnit], S.Firstname + ' ' + S.Surname [StaffName],S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType,
					0 [GrossEarnings], SUM(ISNULL(PD.Amount,0)) [EmployeeDeduction], 0 [CompanyContribution]

			FROM AccPayroll AP
			LEFT JOIN [Lookup] DIV ON AP.DivisionID = DIV.LookupId
			LEFT JOIn Staff S ON AP.StaffID = S.StaffID
			LEFT JOIN [Lookup] BU ON S.JobDepartment = BU.LookupID
			LEFT JOIN AccPayrollDeductions PD ON AP.DocID = PD.DocID AND PD.IsEmployerDeduction = 0

			WHERE	(S.JobDepartment = @BusinessUnitId OR @BusinessUnitId IS NULL) AND (AP.DivisionID = @DivisionID OR @DivisionID IS NULL) AND
					(AP.StaffID = @StaffID OR @StaffID IS NULL) AND (CONVERT(DATE,AP.DatePaid) >= @FromDate OR @FromDate IS NULL) AND
					(CONVERT(DATE,AP.DatePaid) <= @ToDate OR @ToDate IS NULL) AND
					(@DocIdArray IS NULL OR  CharIndex(',' + convert(varchar, AP.DocID) +',' ,  ',' + @DocIdArray + ',') > 0)

			GROUP BY AP.DocID, DIV.Value, BU.Value, S.Firstname + ' ' + S.Surname,S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType

			UNION ALL

			Select	AP.DocID, DIV.Value [Division], BU.Value [BusinessUnit], S.Firstname + ' ' + S.Surname [StaffName],S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType,
					0 [GrossEarnings], 0 [EmployeeDeduction], SUM(ISNULL(PD.Amount,0)) [CompanyContribution]

			FROM AccPayroll AP
			LEFT JOIN [Lookup] DIV ON AP.DivisionID = DIV.LookupId
			LEFT JOIn Staff S ON AP.StaffID = S.StaffID
			LEFT JOIN [Lookup] BU ON S.JobDepartment = BU.LookupID
			LEFT JOIN AccPayrollDeductions PD ON AP.DocID = PD.DocID AND PD.IsEmployerDeduction = 1

			WHERE	(S.JobDepartment = @BusinessUnitId OR @BusinessUnitId IS NULL) AND (AP.DivisionID = @DivisionID OR @DivisionID IS NULL) AND
					(AP.StaffID = @StaffID OR @StaffID IS NULL) AND (CONVERT(DATE,AP.DatePaid) >= @FromDate OR @FromDate IS NULL) AND
					(CONVERT(DATE,AP.DatePaid) <= @ToDate OR @ToDate IS NULL) AND
					(@DocIdArray IS NULL OR  CharIndex(',' + convert(varchar, AP.DocID) +',' ,  ',' + @DocIdArray + ',') > 0)

			GROUP BY AP.DocID, DIV.Value, BU.Value, S.Firstname + ' ' + S.Surname,S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType
		) A

		GROUP BY A.DocID, A.[Division], A.[BusinessUnit], A.[StaffName],A.StaffNum,A.StaffID, A.DocStatus, A.DateCreated, A.DatePaid, A.PeriodType
	) B

	SELECT * 
	FROM(
		SELECT	SUM(A.[GrossEarnings]) [TOTAL_GROSS], SUM([EmployeeDeduction]) [TOTAL_DEDUCTIONS], (SUM(A.[GrossEarnings]) - SUM([EmployeeDeduction])) [TOTAL_NET]
		FROM(
			Select	AP.DocID, DIV.Value [Division], BU.Value [BusinessUnit], S.Firstname + ' ' + S.Surname [StaffName],S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType,
					SUM(ISNULL(PE.Amount,0)) [GrossEarnings], 0 [EmployeeDeduction], 0 [CompanyContribution]

			FROM AccPayroll AP
			LEFT JOIN [Lookup] DIV ON AP.DivisionID = DIV.LookupId
			LEFT JOIn Staff S ON AP.StaffID = S.StaffID
			LEFT JOIN [Lookup] BU ON S.JobDepartment = BU.LookupID
			LEFT JOIN AccPayrollEarnings PE ON AP.DocID = PE.DocID

			WHERE	(S.JobDepartment = @BusinessUnitId OR @BusinessUnitId IS NULL) AND (AP.DivisionID = @DivisionID OR @DivisionID IS NULL) AND
					(AP.StaffID = @StaffID OR @StaffID IS NULL) AND (CONVERT(DATE,AP.DatePaid) >= @FromDate OR @FromDate IS NULL) AND
					(CONVERT(DATE,AP.DatePaid) <= @ToDate OR @ToDate IS NULL) AND
					(@DocIdArray IS NULL OR  CharIndex(',' + convert(varchar, AP.DocID) +',' ,  ',' + @DocIdArray + ',') > 0)

			GROUP BY AP.DocID, DIV.Value, BU.Value, S.Firstname + ' ' + S.Surname,S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType

			UNION ALL

			Select	AP.DocID, DIV.Value [Division], BU.Value [BusinessUnit], S.Firstname + ' ' + S.Surname [StaffName],S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType,
					0 [GrossEarnings], SUM(ISNULL(PD.Amount,0)) [EmployeeDeduction], 0 [CompanyContribution]

			FROM AccPayroll AP
			LEFT JOIN [Lookup] DIV ON AP.DivisionID = DIV.LookupId
			LEFT JOIn Staff S ON AP.StaffID = S.StaffID
			LEFT JOIN [Lookup] BU ON S.JobDepartment = BU.LookupID
			LEFT JOIN AccPayrollDeductions PD ON AP.DocID = PD.DocID AND PD.IsEmployerDeduction = 0

			WHERE	(S.JobDepartment = @BusinessUnitId OR @BusinessUnitId IS NULL) AND (AP.DivisionID = @DivisionID OR @DivisionID IS NULL) AND
					(AP.StaffID = @StaffID OR @StaffID IS NULL) AND (CONVERT(DATE,AP.DatePaid) >= @FromDate OR @FromDate IS NULL) AND
					(CONVERT(DATE,AP.DatePaid) <= @ToDate OR @ToDate IS NULL) AND
					(@DocIdArray IS NULL OR  CharIndex(',' + convert(varchar, AP.DocID) +',' ,  ',' + @DocIdArray + ',') > 0)

			GROUP BY AP.DocID, DIV.Value, BU.Value, S.Firstname + ' ' + S.Surname,S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType

			UNION ALL

			Select	AP.DocID, DIV.Value [Division], BU.Value [BusinessUnit], S.Firstname + ' ' + S.Surname [StaffName],S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType,
					0 [GrossEarnings], 0 [EmployeeDeduction], SUM(ISNULL(PD.Amount,0)) [CompanyContribution]

			FROM AccPayroll AP
			LEFT JOIN [Lookup] DIV ON AP.DivisionID = DIV.LookupId
			LEFT JOIn Staff S ON AP.StaffID = S.StaffID
			LEFT JOIN [Lookup] BU ON S.JobDepartment = BU.LookupID
			LEFT JOIN AccPayrollDeductions PD ON AP.DocID = PD.DocID AND PD.IsEmployerDeduction = 1

			WHERE	(S.JobDepartment = @BusinessUnitId OR @BusinessUnitId IS NULL) AND (AP.DivisionID = @DivisionID OR @DivisionID IS NULL) AND
					(AP.StaffID = @StaffID OR @StaffID IS NULL) AND (CONVERT(DATE,AP.DatePaid) >= @FromDate OR @FromDate IS NULL) AND
					(CONVERT(DATE,AP.DatePaid) <= @ToDate OR @ToDate IS NULL) AND
					(@DocIdArray IS NULL OR  CharIndex(',' + convert(varchar, AP.DocID) +',' ,  ',' + @DocIdArray + ',') > 0)

			GROUP BY AP.DocID, DIV.Value, BU.Value, S.Firstname + ' ' + S.Surname,S.StaffNum,S.StaffID, AP.DocStatus, AP.DateCreated, AP.DatePaid, PeriodType
		) A
	) B

END
GO