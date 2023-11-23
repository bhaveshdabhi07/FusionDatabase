SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[GetOpportunityDetais]
@Id as int
AS
/***************************************************************************

Created by        :     Hemanshu	

Created date      :     2019/06/20

Last modified by  :     Hemanshu

Last modified     :     2019/06/20

Comments		  :    

***************************************************************************/
BEGIN

DECLARE @DisplayAccountNumber varchar(10) = (select SettingValue from SystemSetting where SettingName = 'DISPLAY_ACCOUNT_NUMBER_WITH_COMPANY')

select o.OpportunityID as ID,o.entityID as companyID,
e.Company + (CASE WHEN @DisplayAccountNumber = 'TRUE' THEN ' - ' + e.accountnum ELSE '' END) as company, o.ProbabilityID,o.StatusID,
o.SalesConsID as salesconsultantID,o.Product,o.CostPrice,o.SellingPrice,o.Qty,
convert(varchar, o.NextDate, 103) as nextDate,
convert(varchar,o.SaleDate, 103) as sellingDate,
o.Notes,o.SalesPresalesID,
o.SaleLeadID,o.SalesTeleID,o.Settlement,o.TotalCost,o.GrossProfit,
ec.Phone1 as TelNo,ec.Cell as CellNo,ec.Email,JT.LookupID as JobTitle,
(ec.FirstName + ' '+ ec.Surname) as ContactName,ec.EntityContactID as ContactId

from Opportunities o
Left join entity e on o.entityID = e.EntityID
left Join OpportunitiesContacts oc 
left Join EntityContact ec on oc.ContactID = ec.EntityContactID
left join Lookup as JT on EC.JobTitle=JT.LookupID
on o.OpportunityID = oc.OpportunityID
where o.OpportunityID=@Id
END
GO