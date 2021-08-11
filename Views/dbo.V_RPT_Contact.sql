SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_RPT_Contact]
AS
SELECT   
    ISNULL(SC.SalesConsultant, '') as [Sales Consultant],
    ISNULL(c.Category, '') as [Category],
    ISNULL(AccT.AccType, '') as [Account Type],
    ISNULL(D.Division,  '') as [Division],
    ISNULL(t.Type, '') as [Type],
    ISNULL(STB.[Sub Type], '') as [Sub Type], 
    ISNULL(ec.EntityContactID, '') as [Contact ID],
    ISNULL(AlternateContactID, '') as [Alternate Contact ID], 
    ISNULL(e.Company,  '') as [Company],
	ISNULL(EC.JobTitle, '') as [Job Title], 
    ISNULL(ec.Title , '') as [Title],
    ISNULL(ec.Initials, '') as Initials, 
    ISNULL(ec.Firstname, '') as [First Name], 
    ISNULL(ec.Surname, '') as [Surname], 
    ISNULL(ec.Phone1, '') as [Phone 1], 
    ISNULL(ec.Phone2, '') as [Phone 2], 
    ISNULL([Addition 5], '') as [Addition 5],
    ISNULL([Addition 6], '') as [Addition 6],
    ISNULL([Addition 7], '') as [Addition 7],
    ISNULL([Addition 8] , '') as [Addition 8],
    ISNULL(ec.Phone3,  '') as [Phone 3],
    ISNULL(ec.HomePhone,  '') as [Home Phone],
    ISNULL(ec.Cell,  '') as [Cell],
    ISNULL(ec.Fax,  '') as [Fax],
    ISNULL(ec.Email,  '') as [Email],
    Birthdate as [Birth Date], 
    ISNULL(Ext, '') as [Extention],
    ISNULL(lbdep.Department, '') as [Department],
     ISNULL(lbind.[Industry], '') as [Industry],
    ISNULL(Spouse, '') as [spouse],
    ISNULL(AsstTitle, '') as [AsstTitle],
    ISNULL(AsstName, '') as [AsstName],
    ISNULL(AsstPhone, '') as [AsstPhone],
    ISNULL(AsstExt, '') as [AsstExt],
    ISNULL(eapy.Address1, '') as [Address 1],
    ISNULL(eapy.Address2, '') as [Address 2],
    ISNULL(eapy.Address3, '') as [Address 3],
    ISNULL(eapy.City, '') as [City],
    ISNULL(eapy.State, '') as [State],
    ISNULL(eapy.Code, '') as [Code],
    ISNULL(eapy.Region, '') as [Region],
    ISNULL(eapy.Country, '') as [Country],
    ISNULL(SendEmail, '') as [Send Email],
    ISNULL(SendSMS, '') as [Send SMS],
    ISNULL(ec.AccountNum,  '') as [Account Number],
    ISNULL([Business Category], '') as [Business Category],
    ISNULL([ABC], '') as [ABC],
    CONVERT(VARCHAR, ec.dateadded, 111) as [Created Date], 
    ISNULL(u.username, '') as [Created by],
    ISNULL(EC.Additional1,'') as [Addition 1],
    ISNULL(EC.Additional2,'') as [Addition 2],
    ISNULL(EC.Additional3, '') as [Addition 3],
    ISNULL(EC.Additional4, '') as [Addition 4], 
    CONVERT(VARCHAR, ec.datemodified, 111) as [Last Modified Date],
    ISNULL(OutlookID,'') as [Outlook ID],
    ISNULL(uu.username,'') as [Modified By],
    (SELECT TOP 1 CONVERT(VARCHAR, CAST(CallDate as DATETIME),111) FROM CallLog WHERE ISNULL(AdvCall,0) = 1 AND EntityContactID = ec.EntityContactID ORDER BY CallDate DESC) as [Last Call],
    (SELECT TOP 1 CONVERT(VARCHAR, CAST([Date] as DATETIME), 111) FROM Appointment a 
    LEFT JOIN AppointmentContacts ac on ac.apptID = a.AppointmentID
    WHERE ac.EntityContactID = ec.EntityContactID ORDER BY [Date] DESC) as [Last Appointment],
	NN.Notes as [Number of Notes],
	NC.Calls as [Number of Calls],
    YEAR(EC.dateadded) as [Year Created],
    MONTH(EC.dateadded) as [Month Created],
    YEAR(EC.datemodified) as [Year Modified],
    MONTH(EC.datemodified) as [Month Modified],
	dbo.fn_EntityContactGroups(EC.EntityContactID) as [Groups]
from entitycontact as ec
left join (select lookupid as AccTypeID, value as AccType from lookup where class like 'accounttype') AccT
 on ec.accounttypeid = AccT.AccTypeID
left join (Select lookupid, value from lookup) ls1 on ls1.lookupid = EC.SalesConsID
left join entity e
 on e.entityid = ec.entityid 
left join entitycontactgroup g 
 on ec.entitycontactid = g.entitycontactid 
left join (select lookupid as groupid, value as [Group] from lookup where class like 'group') Gr
 on g.groupid = Gr.groupid 
left join( select staffid as SalesConsid, FirstName + ' ' + IsNull(Surname,'') As SalesConsultant from staff) SC
on ec.salesconsid = SC.SalesConsID
left join (select lookupid as typeid, value as type from lookup where class like 'type') t
 on ec.entitytypeid = t.typeid 
left join (select lookupid as categoryid, value as category from lookup where class like 'category') c
 on ec.entitycategoryid = c.categoryid 
left join (select lookupid as SourceTypeID, value as SourceType from lookup where class like 'Source Type') s
 on ec.ContTypeID = s.SourceTypeID 
left join (select lookupid as InterestID, value as Interest from lookup where class like 'Interest') i
 on ec.InterestID = i.InterestID 
left join (select lookupid as ABCID, value as ABC from lookup where class like 'ABC') lABC
 on ec.abccatid = lABC.ABCID  
left join (select lookupid as PositionID, value as Position from lookup where class like 'Position') p
 on ec.PositionID = p.PositionID 
left join users u
 on ec.entitycontactcreatorid = u.userid 
left join users uu on ec.EntityContactUpdaterID = uu.userid 
left join entitycontactdivision ed
 on ed.entitycontactid = ec.entitycontactid 
left join (select lookupid as DivisionID, value as Division from lookup where class like 'Divisions') D
 on D.DivisionID = (SELECT TOP 1 DivisionID FROM EntityContactDivision WHERE EntityContactID = EC.EntityContactID)
left join entityaddress eapo
 on eapo.entityaddressid = ec.postaladdrid 
left join entityaddress eapy
 on eapy.entityaddressid = ec.physicaladdrid
left join EntityContactTypes ect
 on ec.entitycontactid = ect.entitycontactid
left join entityContactMOComm ecmc
 on ec.entitycontactid = ecmc.entitycontactid
left join (select lookupid,value as [Business Category] from lookup ) lbcat
on lbcat.lookupid = ec.buscatid
left join (select lookupid,value as [Department] from lookup ) lbdep
on lbdep.lookupid = ec.DepartmentID
left join (select lookupid,value as [Industry] from lookup ) lbind
on lbind.lookupid = ec.IndustryID
left join (select LinkLookupID,value as [Sub Type] from linklookup ) STB
on STB.LinkLookupID = ec.entitysubtypeid
  left join (select lookupid,value as [Addition 5] from lookup ) lbAD1
on lbAD1.lookupid = ec.AdditionalID5
left join (select lookupid,value as [Addition 6] from lookup ) lbAD2
on lbAD2.lookupid = ec.AdditionalID6
left join (select lookupid,value as [Addition 7] from lookup ) lbAD3
on lbAD3.lookupid = ec.AdditionalID7
left join (select lookupid,value as [Addition 8] from lookup ) lbAD4
on lbAD4.lookupid = ec.AdditionalID8
LEFT JOIN (SELECT EntityContactID, COUNT(*) as Notes FROM Notes GROUP BY EntityContactID) NN
ON NN.EntityContactID = ec.EntityContactID
LEFT JOIN (SELECT EntityContactID, COUNT(*) as Calls FROM Calllog GROUP BY EntityContactID) NC
ON NC.EntityContactID = ec.EntityContactID
WHERE ISNULL(EC.IsSupplier,0) = 0
 GROUP BY jobtitle,ec.EntityContactID, ec.AlternatecontactID, e.Company, ec.Title,ec.Initials , ec.Firstname, ec.Surname, ec.Phone1, ec.Phone2, 
    ec.Phone3, ec.HomePhone, ec.Cell, ec.Fax, ec.Email, ec.Birthdate, ec.Ext, ec.Department, ec.Spouse, ec.AsstTitle, ec.AsstName, ec.AsstPhone, ec.AsstExt, 
        ec.Address1, ec.Address2, ec.Address3, ec.City, ec.State, ec.Code, ec.Region, ec.Country, ec.Province, ec.SendEmail, ec.SendSMS, ec.AccountNum, 
    ec.DateAdded, ec.DateModified, OutlookID,lbdep.Department,lbind.[Industry],STB.[Sub Type],
    ec.address1,ec.address2,ec.address3,ec.city,ec.region,ec.code,ec.country,
    ec.sendemail,ec.sendsms,ec.sendpost,EC.Additional2,EC.Additional3,EC.Additional4 ,[Addition 5],[Addition 5],[Addition 6],[Addition 7],[Addition 8] ,EC.Additional1,
    ec.dateadded,u.username,ec.datemodified,uu.username,eapy.Address1,eapy.Address2,
    eapy.Address3,eapy.City,eapy.State,eapy.Code,eapy.Region,eapy.Country,SC.SalesConsultant,c.Category,AccT.AccType,D.Division,t.Type,ls1.value,[Business Category],
	lABC.ABC, EC.JobTitle, NN.Notes,NC.Calls


GO