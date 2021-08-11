SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create FUNCTION [dbo].[fn_SalesDayTotal](@Date Datetime,@Code int)
	RETURNS VARCHAR(8000)
AS 
BEGIN 

DECLARE @Value VARCHAR(255)
DECLARE @Line Cursor
DECLARE @Return VARCHAR(8000)


SET @Line = CURSOR FAST_FORWARD FOR
	

Select
sum([Total Incl. VAT])
/DAY ( @Date) 
from
(
SELECT 
    A.StockCode as [Code], 
    A.StockDescription as [Description],
    ST.Value as [Stock Type],
    LL.Value as [Sub Type],
    isnull(LS.Value,'') as  [P & D],
    Currency, convert(varchar,avg([R.O.E.]),1) as [Avg. R.O.E], 
    sum([QTY]) as [Qty],
    dbo.fnFormatNumber(sum([Total Ex. VAT])) as [Total Ex. VAT], 
    dbo.fnFormatNumber(sum([Total VAT])) as [Total VAT],
    (sum([Total Incl. VAT])) as [Total Incl. VAT],
    dbo.fnFormatNumber(sum([Est. Cost])) as [Est. Cost],
    dbo.fnFormatNumber(sum([Profit])) as [Profit],
    dbo.fnFormatNumber(sum(CASE [Est. Cost] WHEN 0 THEN 0 ELSE [Profit] / [Est. Cost] END * 100)) as [Margin %],
    dbo.fnFormatNumber(sum(
        CASE [Total Ex. VAT] WHEN 0 THEN 0 ELSE 
        (CASE [Est. Cost] WHEN 0 THEN 0 ELSE ([Total Ex. VAT] - [Est. Cost]) / [Total Ex. VAT] END * 100) 
        END)) as [GP]
        ,PriceEx
FROM 
(
    SELECT Convert(Varchar,DD.LineID) + '#' + DocType as [DocID], DocType as [Doc. Type], left('00000000', 8- len(DM.DocNo)) + convert(varchar,DM.DocNo) as [Doc. No.], 
    DM.DivisionID as [DivisionID], DM.EntityID ,isnull(DM.UseEC,0) as [UseEC],
    [ClientPO], P.ProjectName  as [Project],    isnull(DM.Memo,'') as Notes, 
    DateCreated as [Created],
    DateCompleted as [Doc. Date],
    DocStatus as [Status], 
    DM.SalesRepID as [SalesRepID],
    DM.CreatedBy,
    DM.Currency,cast(DM.ROE as money) as [R.O.E.],
    DD.StockCode, 
    DD.StockDescription,
    DD.QTY,
    DD.PriceEx,
    CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Total Ex. VAT] / isnull(DM.ROE,1)) as [Total Ex. VAT], 
    CASE doctype when 'Credit Note' then -1 ELSE 1 END * (([Total Incl. VAT] - [Total Ex. VAT])  / isnull(DM.ROE,1)) as [Total VAT], 
    CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Total Incl. VAT]  / isnull(DM.ROE,1))  as [Total Incl. VAT],
    CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Est. Cost]  / isnull(DM.ROE,1))  as [Est. Cost],
     (
        CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Total Ex. VAT] / isnull(DM.ROE,1))
        -
        CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Est. Cost]  / isnull(DM.ROE,1))
    ) as [Profit],
    DM.Period, DM.BatchID, DD.StockID
    FROM DEBTOR_MASTER DM
    LEFT JOIN (SELECT LineID, DocID, StockID, StockCode,StockDescription,
                Qty,PriceEx,
                (PriceEx * Qty * ((100 - isnull(Discperc,0))/100)  * (isnull(HandlingFeePerc,0) /100 + 1)) as [Total Ex. VAT],
                 (PriceEx * Qty * ((100 - isnull(Discperc,0))/100)  * (isnull(HandlingFeePerc,0) /100 + 1) * (isnull(Tax,0) /100 + 1) ) as [Total Incl. VAT], 
                 Cast((isnull(CostPriceEx,0) * qty) as money) as [Est. Cost], 
                 (PriceEx * Qty * (( isnull(Discperc,0) )/100)) as [Total Discount]
                 FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 ) DD
    ON DM.DocID = DD.Docid
    LEFT JOIN (SELECT MAX(StockID) as [StockID], DocID, StockDescription FROM DEBTOR_DETAIL where  stockid = -5 group by docid, stockdescription ) SD
    ON DM.DocID = SD.DocID
    LEFT JOIN (SELECT ProjectID, ProjectName From Projects) P
    ON DM.ProjectID = P.ProjectID
        where convert(Varchar,DM.DateCompleted,103) between convert(varchar,DATEADD(mm, DATEDIFF(mm, 0, @Date), 0),103) and convert(Varchar, DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, @Date) + 1, 0)),103)

) A
LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [Consultant] FROM Users) U
    On A.SalesRepID = U.UserID
LEFT JOIN (SELECT LookupID, Value FROM Lookup where class ='Divisions') LD
    ON A.DivisionID = LD.LookupID
LEFT JOIN (SELECT EntityID, CASE WHEN isnull(Accountnum,'') ='' THEN Convert(varchar,EntityID) ELSE Accountnum END as [AccountNum], Company,SalesConsID, AlternateCompanyID FROM Entity) E
    ON A.EntityID = E.EntityID AND isnull(A.useEC,0) = 0
LEFT JOIN (SELECT EntityID, CASE WHEN isnull(Accountnum,'') ='' THEN Convert(varchar,EntityID) ELSE Accountnum END as [AccountNum], Company,SalesConsID FROM Entity) EH
    ON E.AlternateCompanyID = EH.EntityID AND isnull(A.useEC,0) = 0
LEFT JOIN (SELECT EntityContactID, CASE WHEN isnull(Accountnum,'') ='' THEN Convert(varchar,EntityContactID) ELSE Accountnum END as [AccountNum],isnull(Firstname,'') + ' ' + isnull(surname,'') as [Contact] FROM EntityContact) EC
    ON A.Entityid = EC.EntityContactID AND isnull(A.useEC,0) = 1
LEFT JOIN (SELECT lookupid,value FROM Lookup where class = 'salescons') ExtSal
    ON E.SalesConsID = ExtSal.lookupid
LEFT JOIN AccStock STK ON STK.StockID = A.StockID
LEFT JOIN Lookup ST ON ST.LookupID = STK.StockType
LEFT JOIN LinkLookup LL ON LL.LinkLookupID = STK.SubTypeID AND LL.LinkedTo = ST.LookupID
left Join Lookup LS on LS.class like 'ResourceSource' and STK.ResourceSource=LS.Lookupid
WHERE  ([Doc. Type] = 'Invoice')   AND  (DocID is not null)and (LS.Lookupid=@Code)
GROUP BY  A.StockCode,A.StockDescription,ST.Value,LL.Value,A.Currency,PriceEx, isnull(LS.Value,'')
)u

Group By [P & D]

SET @Return = ''

OPEN @Line
FETCH NEXT FROM @Line INTO @Value

WHILE @@FETCH_STATUS = 0
BEGIN 
	Set @Return = @Return + @Value + ', '
	FETCH NEXT FROM @Line INTO @Value
END
CLOSE @Line
DEALLOCATE @Line

IF @Return <> ''
BEGIN
	SET @Return =  LEFT(@Return, Len(@Return) - 1)
END
ELSE
BEGIN
	SET @Return = '1'
END 

RETURN @Return

END
GO