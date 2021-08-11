SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


Create  proc [dbo].[DailyCashup_Reports] 
@SDate as datetime
,@EDate as datetime
	
	as

SET NOCOUNT ON;

SELECT DISTINCT
    CashupID
    ,AC.CashupDate as [Date]
    ,U.[User]
    ,AC.[Status]
    ,cast ((SUM(ISNULL([System Cash],0)))as Money) as [System Cash]
    ,cast((SUM(ISNULL([System CC],0)))as money) as [System CC]
    ,cast((SUM(ISNULL([System EFT],0)))as money) as [System EFT]
    
    ,cast((ISNULL(AC.Cash,0))as money) as [Actual Cash]
    ,cast((ISNULL(AC.CreditCard,0)) as money)as [Actual CC]
    ,cast((ISNULL(AC.EFT,0)) as money)as [Actual EFT]
    ,cast((ISNULL(AC.Disburcement,0)) as money)as [Total Disbursements]
    
    ,cast((ISNULL(AC.Suppliers,0)) as money) as [Total Suppliers]
    ,(ISNULL(AC.StaffLoan,0)) as [Total Staff Loans]
    
    ,cast((ISNULL(AC.cFloat,0)) as money)as [Total Float]
    
    ,cast((SUM(ISNULL([System Cash],0)) - ISNULL(AC.Cash,0) - ISNULL(AC.Disburcement,0) - ISNULL(AC.Suppliers,0) - ISNULL(AC.StaffLoan,0))as money) as [Cash Variance] 
    ,cast((SUM(ISNULL([System CC],0)) - ISNULL(AC.CreditCard,0))as money) as [Credit Card Variance] 
    ,cast((SUM(ISNULL([System EFT],0)) - ISNULL(AC.EFT,0))as money) as [EFT Variance]
FROM AccCashup AC
LEFT JOIN (
    
    SELECT DM.CreatedBy,DM.DateCompleted, SUM(ISNULL([Total Incl. VAT],0)) as [System Cash] FROM Debtor_Master DM
    LEFT JOIN (
        SELECT 
            DocID
            ,Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(Tax,0) /100 + 1) ) as [Total Incl. VAT] 
        FROM Debtor_Detail
        GROUP BY DocID
    ) DD
    ON DD.DocID = DM.DocID

    WHERE DocType LIKE 'Payment Receipt' 
    AND PaymentTypeID = (
        SELECT TOP 1 LookupID FROM Lookup WHERE Class LIKE 'PaymentType' AND Value LIKE 'Cash'
    
    )
    Group BY DM.CreatedBy,DM.DateCompleted
) C ON CONVERT(VARCHAR,C.DateCompleted,111) = CONVERT(VARCHAR,AC.CashupDate,111) AND  C.CreatedBy = AC.UserID
LEFT JOIN (
    
    SELECT DM.CreatedBy,DM.DateCompleted, SUM(ISNULL([Total Incl. VAT],0)) as [System CC] FROM Debtor_Master DM
    LEFT JOIN (
        SELECT 
            DocID
            ,Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(Tax,0) /100 + 1) ) as [Total Incl. VAT] 
        FROM Debtor_Detail
        GROUP BY DocID
    ) DD
    ON DD.DocID = DM.DocID

    WHERE DocType LIKE 'Payment Receipt' 
    AND PaymentTypeID = (
        SELECT TOP 1 LookupID FROM Lookup WHERE Class LIKE 'PaymentType' AND Value LIKE 'Credit Card'
    
    )
    Group BY DM.CreatedBy,DM.DateCompleted
) CC ON CONVERT(VARCHAR,CC.DateCompleted,111) = CONVERT(VARCHAR,AC.CashupDate,111) AND  CC.CreatedBy = AC.UserID


LEFT JOIN (
    
    SELECT DM.CreatedBy,DM.DateCompleted, SUM(ISNULL([Total Incl. VAT],0)) as [System EFT] FROM Debtor_Master DM
    LEFT JOIN (
        SELECT 
            DocID
            ,Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(Tax,0) /100 + 1) ) as [Total Incl. VAT] 
        FROM Debtor_Detail
        GROUP BY DocID
    ) DD
    ON DD.DocID = DM.DocID

    WHERE DocType LIKE 'Payment Receipt' 
    AND PaymentTypeID = (
        SELECT TOP 1 LookupID FROM Lookup WHERE Class LIKE 'PaymentType' AND Value LIKE 'EFT'
    
    )
    Group BY DM.CreatedBy,DM.DateCompleted
) EFT ON CONVERT(VARCHAR,EFT.DateCompleted,111) = CONVERT(VARCHAR,AC.CashupDate,111) AND  EFT.CreatedBy = AC.UserID




LEFT JOIN (
    SELECT UserID, ISNULL(Firstname,'') + ' ' + ISNULL(Surname,'') as [User] FROM Users 
) U ON U.UserID = AC.UserID

where ( convert(Varchar,AC.CashupDate ,103) between convert(Varchar,@SDate,103) and convert(Varchar,@EDate,103))

GROUP BY AC.CashupID,CashupDate,U.[User],AC.[Status],AC.Cash,AC.CreditCard,AC.Disburcement,AC.cFloat,AC.EFT,AC.Suppliers,AC.StaffLoan

--exec DailyCashup_Reports '2015-10-03 00:00:00.000','2015-10-03 00:00:00.000'
GO