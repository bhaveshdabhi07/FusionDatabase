SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fn_DocNo](@EntityID INT)
	RETURNS VARCHAR(8000)
AS 
BEGIN 

DECLARE @Value VARCHAR(255)
DECLARE @Line Cursor
DECLARE @Return VARCHAR(8000)


SET @Line = CURSOR FAST_FORWARD FOR
	SELECT Distinct
      isnull(pop.DocPrefix,'') + convert(varchar,case WHEN isnull(DM.PreviousDocID,0) > 0 then PreviousDocID Else DM.DocID END)  as [<docno>]
   
FROM COST_ESTIMATE_MASTER DM
LEFT JOIN ( SELECT Sum(PriceEx * qty) as [TotalEx], SUM(QTY)  as [TotalQty],
            sum(PriceEx * Qty * ((isnull(discperc,0))/100)) as [Discount], 
            sum(PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * (isnull(HandlingFeePerc,0)/100) ) as [Handling], 
            Sum(PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100)  * (J.TAX /100 + 1)) as [TotalIncl],
            J.DocID, 
            SUM(QTY * STK.[WEIGHT]) as [TotalKGs],
            Sum(CostPriceEx * qty) as [TotalCostEx]
            FROM COST_ESTIMATE_DETAIL J
            lEFT JOIN (SELECT StockID, [Weight] FROM ACCSTOCK) STK ON STK.STOCKID=J.STOCKID
            WHERE isnull(ComponentOfLineID,0) = 0 
            Group By J.DocID) DD
    ON DM.DocID = DD.DocID
LEFT JOIN ( SELECT EntityID,Company,LegalName,VATNum,AccountNum,InvoiceTo,Fax,Switchboard,compregnum,SalesConsID ,Comments,PaymentTerms, URL,VendorNumber From Entity) E
    ON DM.Entityid = E.EntityID and isnull(DM.UseEC,0) = 0
LEFT JOIN ( SELECT * FROM [Lookup]) PT 
    ON PT.LookupID =E.PaymentTerms
LEFT JOIN ( SELECT Entitycontactid, isnull(firstname,'') +  ' '+ isnull(surname,'') as [Contact], Accountnum, Email,
            Fax,Phone1,SalesConsID, JobTitle
            FROM EntityContact) EC
    ON DM.Entityid = Ec.EntityContactID and isnull(DM.UseEC,0) = 1
LEFT JOIN ( SELECT Entitycontactid,isnull(firstname,'') +  ' '+ isnull(surname,'') as [Attention],
            ltrim(rtrim(isnull(Title,'') + ' ' + isnull(firstname,'') +  ' '+ isnull(surname,''))) as [FullTitle],
            Accountnum,Email,Fax,Phone1,SalesConsID ,Cell,JobTitle, DepartmentID
            FROM EntityContact) ATT
    ON DM.AttentionOf = Att.EntityContactID 
LEFT JOIN Lookup LDept ON LDept.LookupID = ATT.DepartmentID
LEFT JOIN ( Select Entitycontactid,isnull(firstname,'') +  ' '+ isnull(surname,'') as [AccountContact],Accountnum,
            Email,SalesConsID,Phone1
            FROM EntityContact) AEC
    ON E.InvoiceTo = AEc.EntityContactID 
LEFT JOIN ( SELECT * FROM AccDocumentSetup) DS
    ON DM.DivisionID = DS.DivisionID

LEFT JOIN ( SELECT * FROM DivisionAddress) DA
    ON DM.DivisionID = DA.DivisionID

LEFT JOIN ( SELECT  U.UserID, S.StaffID, isnull(U.Firstname,'') +  ' '  + isnull(U.surname,'') as [SalesCon],
            isnull(S.Tel,'') as [Stel], Isnull(S.Fax,'') as [sFax],Isnull(S.Email,'') as [sMail], ISNULL(S.BusinessEmail,'') AS [sBusinessEmail],
            isnull(S.Cell,'') as [SalesRepCell], isnull(S.Ext,'') as [sExt], LP.[Position], ISNULL(S.Initials,'') AS [initials]
            FROM Users U
            LEFT JOIN (SELECT StaffID, Fax, Email, BusinessEmail, Cell, Ext, Tel, Position, Initials FROM  Staff) S 
            ON U.StaffID= S.StaffID
            LEFT JOIN (SELECT LookupID,Value as [Position] FROM Lookup  WHERE Class LIKE 'jobtitle') LP 
            ON LP.LookupID = S.Position
            ) U 
    ON DM.SalesRepID = U.UserID
LEFT JOIN Lookup LC 
    ON LC.Lookupid =  CASE WHEN  isnull(DM.UseEC,0) = 0 THEN E.SalesConsID ELSE EC.SalesConsID END
--LEFT JOIN ( SELECT * FROM EntityAddress WHERE addresstype like '%Postal%') EA
--    ON E.EntityID = EA.Entityid
LEFT JOIN ( SELECT * FROM EntityAddress WHERE addresstype like '%Delive%') ED
    ON E.EntityID = ED.Entityid
--LEFT JOIN ( SELECT * FROM EntityAddress WHERE addresstype like '%Physic%') EP
--    ON E.EntityID = EP.Entityid
    
    LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%postal%' AND IsDefault = 1) EA
    ON E.Entityid = EA.Entityid
LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%physical%' AND IsDefault = 1) EAPhy
    ON E.Entityid = EAPhy.Entityid
LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%physical%') EP
    ON E.Entityid = EP.Entityid
LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%postal%') EAPoNo
    ON E.Entityid = EAPoNo.Entityid
LEFT JOIN (SELECT * FROM AccPrintoutPrefix) POP
                ON  Pop.DocType = 'Cost Estimate' OR  Pop.DocType = 'Quote' 
LEFT JOIN ( SELECT LookupID, Value as [accCostOther1] FROM Lookup WHERE Class LIKE 'accCostOther1') LPS
    ON LPS.LookupID = DM.accCostOther1
LEFT JOIN ( SELECT LookupID, Value as [accCostOther2] FROM Lookup WHERE Class LIKE 'accCostOther2') LPG
    ON LPG.LookupID = DM.accCostOther2
LEFT JOIN ( SELECT LookupID, Value as [accCostOther3] FROM Lookup WHERE Class LIKE 'accCostOther3') LPT 
    ON LPT.LookupID = DM.accCostOther3
LEFT JOIN ( SELECT LookupID, Value as [Lead From] FROM Lookup WHERE Class LIKE 'LeadFrom') LPK 
    ON LPK.LookupID = DM.PipelineLeadFromId
LEFT JOIN ( SELECT DocID, SUM(NoOfPackages) as [<TotalPacking>], SUM([Length] * Width * Height) as [<volume>], 
            SUM([Weight]) as [<netweight>], SUM(PackageWeight + [Weight]) as [<grossweight>],Origin as [<Origin>],
            Destination as [<Dest>],CalcTotalEx as [<Calc>], max(DeliveryTerms) as [DeliveryTerms]
            FROM SHIPPING_MASTER
            GROUP BY DocID,Origin,Destination,CalcTotalEx,Destination) SH 
    ON SH.DocID = DM.DocID 
Left Join AccTaxType ACT on ACT.TaxTypeID=DM.TaxTypeID    
LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName FROM Projects) P 
                ON P.ProjectID = DM.ProjectID
LEFT JOIN (SELECT * FROM COST_ESTIMATE_DETAIL) CostED on CostED.DocID = DM.DocID
LEFT JOIN (Select * FROM AccStock) STK ON STK.StockID = CostED.StockID
LEFT JOIN (SELECT LookupID, Class, Value FROM Lookup) LResourceType on LResourceType.LookupID = STK.StockType
WHERE DM.ProjectID =  @EntityID 

SET @Return = ''

OPEN @Line
FETCH NEXT FROM @Line INTO @Value

WHILE @@FETCH_STATUS = 0
BEGIN 
	Set @Return = @Return + @Value + '/ '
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
	SET @Return = ''
END 

RETURN @Return

END
GO