SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[GetDealByID] (@DealID INT)  
as  
  
/***************************************************************************  
Created by        :       
Created date      :       
Last modified by  :     Hemendra
Last modified     :     28/11/2024
Comments    :			Changed logic to get Project ID and Project Name
***************************************************************************/  
  
DECLARE @DisplayAccountNumber varchar(10) = (select SettingValue from SystemSetting where SettingName = 'DISPLAY_ACCOUNT_NUMBER_WITH_COMPANY')  
  
SELECT TOP 1
	LD.LeadID AS LeadID,   
	EN.Company + (CASE WHEN @DisplayAccountNumber = 'TRUE' THEN ISNULL(' - ' + EN.accountnum,'') ELSE '' END) as Company,  
	ISNULL(EC.FirstName,'') AS Firstname,   
	ISNULL(EC.Surname,'') AS Surname,   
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
	ISNULL(LD.ProductTypes,(SELECT STUFF ((SELECT DISTINCT ', ' + Convert(varchar(100),StockType)  
		FROM AccStock  
		WHERE StockID IN (select Distinct CED.StockID from COST_ESTIMATE_DETAIL CED join COST_ESTIMATE_MASTER CEM on CED.DocID = CEM.DocID where CEM.PipelineLeadFromId = LD.LeadID)  
		FOR XML PATH(''), TYPE ).value('.',   
	'NVARCHAR(MAX)'), 1, 2, ''))) ProductTypeList,  
	ISNULL(LD.Products,(SELECT STUFF  
		((SELECT DISTINCT ', ' + Convert(varchar(100),StockID)  
		  FROM AccStock  
		  WHERE StockID IN (select Distinct CED.StockID from COST_ESTIMATE_DETAIL CED join COST_ESTIMATE_MASTER CEM on CED.DocID = CEM.DocID where CEM.PipelineLeadFromId = LD.LeadID)  
		  FOR XML PATH(''), TYPE ).value('.','NVARCHAR(MAX)'), 1, 2, ''))) Products, 
	LD.SalesPresalesID,
	LD.SaleLeadID,
	LD.SalesTeleID,
	LD.ExpectedCloseDate,  
	ISNULL(LD.Qty,0) as Qty,  
	PROJ.ProjectID,  
	PROJ.ProjectName,  
	u.FirstName + ' ' + u.Surname as CreatedByName,  
	LD.DateCreated ,
	LABC.value as ABCCat,
	LE.value as EntityType,
	LP.value as ProspectStage,
	md.MachineConfigID MachineID,
	ISNULL(md.MachineNumber + ' - ','') + md.MachineDescription as MachineName,
	SBT.Value as SubTypeName,
	div.Value as Division
FROM LeadDetails AS LD   
LEFT JOIN Entity AS EN 
	ON LD.EntityID = EN.EntityID   
LEFT JOIN Staff AS SALREP 
	ON LD.SalesConsID = SALREP.StaffID  
LEFT JOIN Staff AS SALREP1 
	ON LD.SalesPresalesID = SALREP1.StaffID 
LEFT JOIN Users AS SALREPUSR1 
	ON SALREP1.StaffID = SALREPUSR1.StaffID  
LEFT JOIN Staff AS SALREP2 
	ON LD.SaleLeadID = SALREP2.StaffID 
LEFT JOIN Users AS SALREPUSR2 
	ON SALREP2.StaffID = SALREPUSR2.StaffID 
LEFT JOIN Staff AS SALREP3 
	ON LD.SalesTeleID = SALREP3.StaffID
LEFT JOIN Users AS SALREPUSR3 
	ON SALREP3.StaffID = SALREPUSR3.StaffID 
LEFT JOIN EntityContact AS EC 
	ON LD.EntityContactID = EC.EntityContactID   
LEFT JOIN Lookup AS L 
	ON LD.StatusID = L.LookupID
LEFT JOIN Lookup AS Probability 
	ON LD.ProbabilityID = Probability.LookupID 
LEFT JOIN Lookup AS LF 
	ON LD.LeadFromID = LF.LookupID 
LEFT JOIN Lookup AS IND 
	ON EC.IndustryID = IND.LookupID 
LEFT JOIN Lookup AS REG 
	ON LD.Sales_Region = REG.LookupID
LEFT JOIN Lookup AS JD 
	ON EC.JobTitle = JD.LookupID 
LEFT JOIN COST_ESTIMATE_MASTER CM 
	ON LD.LeadID = CM.PipelineLeadFromId
LEFT JOIN Lookup as SALBRD 
	ON LD.SalesboardID = SALBRD.LookupID
Left Join (Select LeadID, MAX(ProjectID) as [ProjectID] From Projects Where LeadID IS NOT NULL Group By LeadID) MPROJ
	ON LD.LeadID = MPROJ.LeadID
Left Join Projects PROJ
	ON MPROJ.ProjectID = PROJ.ProjectID
LEFT JOIN users u 
	ON LD.CreatedBy = u.UserID  
LEFT JOIN Lookup AS LABC 
	ON LD.ABCCatID = LABC.LookupID
LEFT JOIN Lookup AS LE 
	ON LD.EntityTypeID = LE.LookupID
LEFT JOIN Lookup AS LP 
	ON LD.ProspectStageID = LP.LookupID
LEFT JOIN Lookup AS div 
	ON LD.DivisionID = div.LookupID
LEFT JOIN LeadMachine lm 
	ON lm.LeadMachineMappingID = (select MIN(LeadMachineMappingID) from LeadMachine where LeadID = @DealID Group by LeadID)
LEFT JOIN MachineDetails md 
	ON lm.MachineID = md.MachineConfigID
	LEFT JOIN LinkLookup AS SBT 
	ON LD.EntitySubTypeID = SBT.LinkLookupID
where LD.LeadID = @DealID
GO