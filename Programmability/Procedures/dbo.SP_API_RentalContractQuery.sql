SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_API_RentalContractQuery]
(
@UserID Bigint,@FilterRentalContractID Bigint, @FilterRentalContractNumber varchar(1000), @FilterClientID bigint, @FilterClient varchar(4000), @FilterClientSalesRepID bigint, @FilterClientSalesRep varchar(4000), @FilterShowCompleted  bit
)
AS

--Created by : Hal Fynn
--Created date : 2018/06/07 10:05
--Last modified by : Hal Fynn
--Last modified : 2018/06/07 10:05

SELECT
P.ProjectID  as [RentalContractID],
P.DateAdded As [DateCreated],
P.DateAdded as [DateLastEdited],
P.DivID  as [DivisionID],
LDiv.Value as [Division],
P.ProjectNum as [RentalContractNumber],
P.ProjectName as [RentalContractDescription],
P.ProjectNotes as [RentalContractNotes],
P.ProjectTypeID as [RentalContractTypeID],
LRCT.Value as [RentalContractType],
isnull(R.[Start], getdate()) as [RentalContractStart],
isnull(R.[End], getdate()) as [RentalContractEnd],
P.EntityID as [ClientID],
E.Company as [Client],
E.Accountnum as [ClientAccountNumber],
P.ClientPO as [ClientOrderNumber],
E.SalesConsID as [ClientSalesRepID],
isnull(SR.Firstname, '') + ' ' + isnull(SR.Surname,'') AS [ClientSalesRep],
P.EntityContactID as [ContactPersonID],
isnull(EC.Firstname,'') + ' ' + isnull(EC.Surname,'') as [ContactPerson],
EC.Cell as [ContactPersonCell],
isnull(EC.Phone1,E.Switchboard) as [ContactPersonPhone],
isnull(P.IsComplete,0) as [IsComplete]
FROM Projects P
LEFT JOIN Lookup LDiv
ON P.DivID = LDiv.LookupID
LEFT JOIN (SELECT entityID, AccountNum, Company, switchboard, SalesConsID FROM Entity) E
ON P.EntityID = E.EntityID
LEFT JOIN (SELECT EntityContactID, Firstname, Surname, Cell, Phone1 FROM EntityContact ) EC
ON P.EntityContactID = EC.EntityContactID
LEFT JOIN Lookup LRCT
ON P.ProjectTypeID = LRCT.Lookupid
LEFT JOIN (SELECT StaffID, Firstname, Surname FROM Staff) SR
ON E.SalesConsID = SR.StaffID
LEFT JOIN (SELECT min(startdate) as [Start], max(EndDate) as [End], DocID FROM Rental WHERE DocType = 'Contract' GROUP BY DocID) R
ON R.DocID = P.ProjectID
where P.IsContract = 1
AND P.DivID  in ( SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)
AND ( P.Projectid =@FilterRentalContractID OR isnull(@FilterRentalContractID,0) = 0  )
AND ( P.ProjectNum  like '%' + @FilterRentalContractNumber + '%' OR isnull(@FilterRentalContractNumber,'') = '' )
AND ( P.EntityID =@FilterClientID OR isnull(@FilterClientID,0) = 0  )
AND ( E.Company  like '%' + @FilterClient + '%' OR E.AccountNum  like '%' + @FilterClient + '%' OR isnull(@FilterClient,'') = '' )
AND ( E.SalesConsID  =@FilterClientSalesRepID OR isnull(@FilterClientSalesRepID,0) = 0  )
AND ( isnull(SR.Firstname, '') + ' ' + isnull(SR.Surname,'') like '%' + @FilterClientSalesRep + '%' OR isnull(@FilterClientSalesRep,'') = '' )
AND ( isnull(P.IsComplete,0) = 0 OR isnull(@FilterShowCompleted,0) = 1 )
GO