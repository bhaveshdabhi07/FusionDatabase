SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[GetDealByID] (@DealID INT)  
as  
  
/***************************************************************************  
Created by        :       
Created date      :       
Last modified by  :     Bhavesh Dabhi
Last modified     :     28/10/2024
Comments    :			Added Machine Details in list
***************************************************************************/  
  
DECLARE @DisplayAccountNumber varchar(10) = (select SettingValue from SystemSetting where SettingName = 'DISPLAY_ACCOUNT_NUMBER_WITH_COMPANY')  
  
SELECT   
LD.LeadID AS LeadID,   
EN.Company + (CASE WHEN @DisplayAccountNumber = 'TRUE' THEN ISNULL(' - ' + EN.accountnum,'') ELSE '' END) as Company,  
EC.FirstName AS Firstname,   
EC.Surname,   
LD.DateCreated,   
L.Value AS Status,   
Probability.Value AS Probability,   
EN.EntityID AS EntityID,   
EC.EntityContactID AS EntityContactID,   
L.LookupID AS StatusID,   
Probability.LookupID AS ProbabilityID,   
LD.LeadFromID AS LeadFromID,   
LF.Value AS LeadFromName,   
LD.LeadDocument as LeadImageName,  
LD.SalesConsID AS SalesRepID,   
SALREP.FirstName + ' ' + SALREP.Surname AS SalesRepname,  
SALREPUSR1.FirstName + ' ' + SALREPUSR1.Surname AS SalesPresalesName,  
SALREPUSR2.FirstName + ' ' + SALREPUSR2.Surname AS SaleLeadName,  
SALREPUSR3.FirstName + ' ' + SALREPUSR3.Surname AS SalesTeleName,  
EC.JobTitle AS JobTitle,   
JD.Value AS JobTileName,   
EC.Email AS Email,   
LD.DivisionID AS DivisionID,   
EC.IndustryID AS IndustryID,   
IND.Value AS IndustryName,   
EC.Cell AS Cell,   
EC.Phone1 AS Tel,   
CONVERT(bit, 'false') AS isExpired,   
LD.Sales_Region AS Region,   
REG.Value AS RegionName,   
CONVERT(bit,'false') as isNoteCaptured ,  
LD.EntityTypeID,  
LD.EntitySubTypeID,  
LD.ABCCatID,  
LD.PortionQuoteID,  
LD.SalesboardID,  
SALBRD.Value as [SalesBoard],  
LD.LeadName,  
LD.Notes as Note,  
LD.ProspectStageID,  
CM.DocID,  
Case ISNULL(EN.InActive,0) when 0 then Convert(bit,0) else Convert(bit,1) end as isEntityActive,  
Case ISNULL(EC.InActive,1) when 0 then Convert(bit,0) else Convert(bit,1) end as isEntityContactActive,  
LD.InitialAmount as Value,   
  
    ISNULL(LD.ProductTypes,(SELECT        STUFF  
                                    ((SELECT DISTINCT ', ' + Convert(varchar(100),StockType)  
                                        FROM            AccStock  
                                        WHERE        StockID IN (select Distinct CED.StockID from COST_ESTIMATE_DETAIL CED join COST_ESTIMATE_MASTER CEM on CED.DocID = CEM.DocID where CEM.PipelineLeadFromId = LD.LeadID)  
           FOR XML PATH(''), TYPE ).value('.',   
                                                                 'NVARCHAR(MAX)'), 1, 2, ''))) ProductTypeList,  
    ISNULL(LD.Products,(SELECT        STUFF  
                                      ((SELECT DISTINCT ', ' + Convert(varchar(100),StockID)  
                                        FROM            AccStock  
                                        WHERE        StockID IN (select Distinct CED.StockID from COST_ESTIMATE_DETAIL CED join COST_ESTIMATE_MASTER CEM on CED.DocID = CEM.DocID where CEM.PipelineLeadFromId = LD.LeadID)  
           FOR XML PATH(''), TYPE ).value('.',   
                                                                 'NVARCHAR(MAX)'), 1, 2, ''))) Products, LD.SalesPresalesID, LD.SaleLeadID, LD.SalesTeleID, LD.ExpectedCloseDate,  
                 ISNULL(LD.Qty,0) as Qty,  
                 P.ProjectID,  
                 P.ProjectName,  
                 u.FirstName + ' ' + u.Surname as CreatedByName,  
                 LD.DateCreated ,
				 LABC.value as ABCCat,
				 LE.value as EntityType,
				 LP.value as ProspectStage,
				 ISNULL(md.MachineNumber + ' - ','') + md.MachineDescription as MachineName

      FROM            dbo.LeadDetails AS LD LEFT OUTER JOIN  
                                dbo.Entity AS EN ON LD.EntityID = EN.EntityID LEFT OUTER JOIN  
                                dbo.Staff AS SALREP ON LD.SalesConsID = SALREP.StaffID LEFT OUTER JOIN  
        dbo.Staff AS SALREP1 ON LD.SalesPresalesID = SALREP1.StaffID LEFT OUTER JOIN  
		dbo.Users AS SALREPUSR1 ON SALREP1.StaffID = SALREPUSR1.StaffID LEFT OUTER JOIN  
        dbo.Staff AS SALREP2 ON LD.SaleLeadID = SALREP2.StaffID LEFT OUTER JOIN  
		dbo.Users AS SALREPUSR2 ON SALREP2.StaffID = SALREPUSR2.StaffID LEFT OUTER JOIN  
        dbo.Staff AS SALREP3 ON LD.SalesTeleID = SALREP3.StaffID LEFT OUTER JOIN  
		dbo.Users AS SALREPUSR3 ON SALREP3.StaffID = SALREPUSR3.StaffID LEFT OUTER JOIN  
                                dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID LEFT OUTER JOIN  
                                dbo.Lookup AS L ON LD.StatusID = L.LookupID LEFT OUTER JOIN  
                                dbo.Lookup AS Probability ON LD.ProbabilityID = Probability.LookupID LEFT OUTER JOIN  
                                dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID LEFT OUTER JOIN  
                                dbo.Lookup AS IND ON EC.IndustryID = IND.LookupID LEFT OUTER JOIN  
        dbo.Lookup AS REG ON LD.Sales_Region = REG.LookupID LEFT OUTER JOIN  
                                dbo.Lookup AS JD ON EC.JobTitle = JD.LookupID LEFT OUTER JOIN  
        dbo.COST_ESTIMATE_MASTER CM ON LD.LeadID = CM.PipelineLeadFromId LEFT OUTER JOIN  
        dbo.Lookup as SALBRD ON LD.SalesboardID = SALBRD.LookupID LEFT OUTER JOIN  
        dbo.Projects as P ON LD.LeadID = P.LeadID left outer join  
        dbo.users u on LD.CreatedBy = u.UserID  
        LEFT OUTER JOIN   dbo.Lookup AS LABC ON LD.ABCCatID = LABC.LookupID
		LEFT OUTER JOIN   dbo.Lookup AS LE ON LD.EntityTypeID = LE.LookupID
		LEFT OUTER JOIN   dbo.Lookup AS LP ON LD.ProspectStageID = LP.LookupID
		LEFT OUTER JOIN	  dbo.LeadMachine lm ON lm.LeadMachineMappingID = (select MIN(LeadMachineMappingID) from LeadMachine where LeadID = @DealID Group by LeadID)
		LEFT OUTER JOIN  dbo.MachineDetails md on lm.MachineID = md.MachineConfigID
where LD.LeadID = @DealID
GO