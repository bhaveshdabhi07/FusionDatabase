SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE       VIEW [dbo].[V_CLAIM_LIST]
AS
select 
clm.DocNo,
clm.DocID,
clm.CreatedBy,
clm.DateCreated,
clm.DateCompleted,
clm.DocType,
clm.DocStatus,
clm.ClientPO,
clm.Memo,
clm.PreviousDocID,
clm.ClientID,
clm.SupplierID,
sup.Company as SupplierName,
clm.StockID,
clm.StockDescription,
clm.Currency,
clm.ROE,
clm.Qty,
clm.Length,
clm.SerialNumber,
clm.PriceCategoryID,
ROUND(clm.CostPriceEx,2) as CostPriceEx,
ROUND(clm.CostPriceEx * ((100 + clm.Tax) / 100),2)  as [CostPriceIncVAT],
 clm.PriceEx,
 clm.TaxTypeID,
 clm.Tax,
ROUND(((clm.CostPriceEx) * clm.Qty),2)  as [TotalExVAT],
ROUND((clm.CostPriceEx * clm.Qty) * ((100 + clm.Tax) / 100),2)  as [TotalIncVAT],
 clm.FromContainerID,
 clm.ToContainerID,
 clm.DivisionID,
 clm.ProjectID,
 clm.AssetID,
 clm.ReportCategoryID,
 clm.ProcessedBy,
 clm.BankAccountID,
 clm.PODocID,
 clm.setreminder,
 clm.ReminderDate,
 clm.OverrideGLCodeID,
 clm.BillingStatus,
 clm.JobDepartmentID,
 clm.ActualClaimDate,
 IsNull(crtby.FirstName,'')+' '+IsNull(crtby.Surname,'') as CreatedName,
 IsNull(autby.FirstName,'')+' '+IsNull(autby.Surname,'') as AuthorisedName,
 div.Value as DivisionName,
 iif(isnull(prjdiv.value2,'')!='',prjdiv.value2,div.value2) as DivisionLogo,
 ent.Company as ClientName, 
 ent.accountnum as ClientAccountNo,
 IsNull(prj.ProjectNum,'')+' '+IsNull(prj.ProjectName,'') as  ProjectName,
 jobdep.Value as JobDepartmentName,
 clm.ApprComments,
 clm.Claims_Urgent,
 clm.Appr1,
 clm.Appr2,
 clm.Appr3,
 clm.isAppr1,
 clm.isAppr2,
 clm.isAppr3,
 crtby.FirstName as Firstname,
 crtby.Surname,
 stff.StaffID,
 stff.StaffNum as EmployeeNo,
 stff.StaffPicture as StaffPic,
 prj.ProjectNum as ProjectCode,
 module.ModuleName WorkcodeDetail,
 clm.Workcode,
 clm.StockCode,
 clm.DocumentName,
 SUBSTRING(cal.GeneralDescription, 1, 30) as Task,
 SUBSTRING(cali.Description, 1, 30) as SubTask,
 clm.TaskID,
 clm.SubTaskID,
 stff.StaffPicture,
 IsNull(STUFF((case when (clm.isAppr1 = 1 or clm.Appr1 is null) then '' else ','+Isnull(Ap1.Firstname+' ','')+Isnull(Ap1.Surname,'') end )+
(case when (clm.isAppr2 = 1 or clm.Appr2 is null) then '' else ','+Isnull(Ap2.Firstname+' ','')+Isnull(Ap2.Surname,'') end)+
(case when (clm.isAppr3 = 1 or clm.Appr3 is null) then '' else  ','+Isnull(Ap3.Firstname+' ','')+Isnull(Ap3.Surname,'') end),1,1,''),'') as PendingApprovers,
IsNull(STUFF((case when Isnull(Ap1.Firstname+' ','') + Isnull(Ap1.Surname, '') = '' then '' else ','+Isnull(Ap1.Firstname+' ','')+Isnull(Ap1.Surname,'') end )+
(case when Isnull(Ap2.Firstname+' ','') + Isnull(Ap2.Surname, '') = '' then '' else ','+Isnull(Ap2.Firstname+' ','')+Isnull(Ap2.Surname,'') end)+
(case when Isnull(Ap3.Firstname+' ','') + Isnull(Ap3.Surname, '') = '' then '' else  ','+Isnull(Ap3.Firstname+' ','')+Isnull(Ap3.Surname,'') end),1,1,''),'') as Approvers,
Ap1.StaffPicture StaffPictureAppr1,Ap2.StaffPicture StaffPictureAppr2,Ap3.StaffPicture StaffPictureAppr3,Isnull(Ap1.Firstname+' ','')+Isnull(Ap1.Surname,'') as Appr1Name,
Isnull(Ap2.Firstname+' ','')+Isnull(Ap2.Surname,'') as Appr2Name,
Isnull(Ap3.Firstname+' ','')+Isnull(Ap3.Surname,'') as Appr3Name,
l.Value as ReferenceName,
clm.ReferenceID,
(select top 1 IPAddress + ' | ' + Convert(varchar,Date,120) from ExpenseStatusLog where DocID = clm.DocID order by date desc) as OnlineAuthorize,
clm.isRejected,
clm.isAccepted
from EXPENDITURE_MASTER clm
left join Users crtby
 on clm.CreatedBy = crtby.UserID
 left join Users autby
 on clm.ProcessedBy = autby.UserID
 left join  Lookup div
 on clm.DivisionID = div.LookupID
 left join Projects prj
 on clm.ProjectID = prj.ProjectID
  left join  Lookup prjdiv
 on prj.DivID = prjdiv.LookupID
 left join (select LookupID,Value from Lookup where Class = 'jobdepartment') jobdep
 on clm.JobDepartmentID = jobdep.LookupID
 left join Entity ent
 on clm.ClientID = ent.EntityID
 left join Modules module
on clm.Workcode = module.ModuleID
 left join ClientActivityList cal
on clm.TaskID = cal.ClientActivityListID
 left join ClientActivityListItem cali
on clm.SubTaskID = cali.ClientActivityListItemID
left join Staff stff 
on stff.StaffID = crtby.StaffID
left join Staff Ap1
on clm.Appr1 = ap1.StaffID
left join Staff Ap2
on clm.Appr2 = ap2.StaffID
left join Staff Ap3
on clm.Appr3 = ap3.StaffID
left join  Lookup l
on clm.ReferenceID = l.LookupID
left join Entity sup
 on clm.SupplierID = sup.EntityID
where  DocType = 'Expense Claim'
GO