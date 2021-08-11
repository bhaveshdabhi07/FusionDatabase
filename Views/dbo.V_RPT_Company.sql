SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_RPT_Company]
AS
select 
    e.EntityID,     
    Company, 
    LegalName as [Legal Name],
	EC.Contact,
    [Holding Company],
    sc.SalesConsultant as [Sales Consultant], 
    CONVERT(VARCHAR, DateAdded, 111) as [Date Added],
    Switchboard, 
    Fax, 
    URL, 
    e.Email, 
    VATNum as [VAT Number], 
    VATExemptNum as [VAT Exempt Number],     
    MenthodOfContact as [Method Of Contact], 
    Website as [Web Site],      
    CompRegNum as [Registration Number],
    isnull(u.Firstname,'')+' '+isnull(u.Surname,'') As [Creator],
    [Payment Terms],
    e.RefNo as [Reference Number],
    e.modifiedby as [Modified By],
	CONVERT(VARCHAR, e.DateModified, 111) as [Date Modified],
    abc.abcCategory as [ABC],
    Category,
    ODM.AccStatus as [Accounts Status],
    b.Buscat as [Business Category],
    t.type as [Type],
	LTS.Value as [Sub Type],
	dbo.fn_EntityGroups(E.EntityID) as [Group],
    AccT.AccType as [Account Type],
    e.AccountNum as [Account Number],
    ClientRating as [Client Rating],
    ManualRating as [Manual Rating],
	VendorNumber as [Vendor Number],
    [Send Accounts To Contact],
    [Send Accounts To Email],
    dbo.fnFormatNumber(isnull(e.DebitOrder,0)) as [Debit Order Amt.],
	A.Address1 as [Physical Address 1],
	A.Address2 as [Physical Address 2],
	A.Address3 as [Physical Address 3],
	A.City as [Physical Area],
	A.Region as [Physical Province],
	A.Code as [Physical Code],
	A.Country as [Physical Country],
	AP.Address1 as [Postal Address 1],
	AP.Address2 as [Postal Address 2],
	AP.Address3 as [Postal Address 3],
	AP.City as [Postal Area],
	AP.Region as [Postal Province],
	AP.Code as [Postal Code],
	AP.Country as [Postal Country],
	Case isnull(AcceptsBackOrders, 0 ) When 0 then 'False'
		when 1 then 'True'
	end as [Accepts Backorders],
	convert(Varchar,NextCallDate,111) as [Next Call Date],
	Case isnull(IsBirthdaySupplier, 0) When 0 then 'False'
			when 1 then 'True'
	end as [Birthday Supplier],
	Case isnull(IsBirthdayCourier, 0) When 0 then 'False'
			when 1 then 'True'
	end as [Birthday Courier],
	Case isnull(IsAnniversarySupplier, 0) When 0 then 'False'
			when 1 then 'True'
	end as [Aniversary Supplier],
	Case isnull(IsAnniversaryCourier, 0) When 0 then 'False'
			when 1 then 'True'
	end as [Aniversary Courier],
	Case isnull(IsAccountSupplier, 0) When 0 then 'False'
			when 1 then 'True'
	end as [Account Supplier],
	NN.Notes as [Number of Notes]
from entity e WITH(NOLOCK)

LEFT JOIN (
	SELECT 
		ToEntityCategoryID
		,EntityID
		,ChangeDate
	FROM EntityCategoryHist WITH(NOLOCK)
) ECH ON ECH.EntityID = E.EntityID

LEFT JOIN (
	SELECT LookupID, Value as [CategoryTo] FROM Lookup WITH(NOLOCK) WHERE Class LIKE 'category'
) ECT ON ECT.LookupID = ECH.ToEntityCategoryID

LEFT JOIN (
	SELECT 
		LookupID
		, Value as [Payment Terms] 
	FROM Lookup WITH(NOLOCK)
) lp ON lp.lookupid = E.PaymentTerms
left join (
	select 
		lookupid as typeid
		, value as type 
	from lookup WITH(NOLOCK)
	where class like 'type'
) t 
on e.entitytypeid = t.typeid
LEFT JOIN LinkLookup LTS ON LTS.LinkLookupID = E.entitysubtypeid
left join (
	select 
		lookupid as categoryid
		, value as category 
	from lookup WITH(NOLOCK) 
	where class like 'category'
) c 
on e.entitycategoryid = c.categoryid
left join (
	SELECT 
		UserID
		, Firstname
		, Surname
		, Username 
	FROM users WITH(NOLOCK)
) u 
on e.entitycreatorid = u.userid

LEFT JOIN EntityAddress a  WITH(NOLOCK)
ON A.EntityID = E.EntityID 
AND A.EntityAddressID = (SELECT TOP 1 EntityAddressID FROM EntityAddress WITH(NOLOCK) WHERE EntityID = E.EntityID AND AddressType like 'Phys%')

LEFT JOIN EntityAddress AP  WITH(NOLOCK)
ON AP.EntityID = E.EntityID 
AND AP.EntityAddressID = (SELECT TOP 1 EntityAddressID FROM EntityAddress WITH(NOLOCK) WHERE EntityID = E.EntityID AND AddressType like 'Pos%')

left join (
	select 
		lookupid as buscatid
		, value as buscat 
	from lookup  WITH(NOLOCK)
	where class like 'buscat'
) b on e.buscatid = b.buscatid
left join (
	select 
		lookupid as abccategoryid
		, value as abccategory 
	from lookup  WITH(NOLOCK)
	where class like 'abc'
) abc on e.abccatid = abc.abccategoryid
left join (
	select 
		lookupid as AccTypeid
		, value as AccType 
	from lookup WITH(NOLOCK) where class like 'accounttype'
) AccT on e.accounttypeid = AccT.AccTypeid
left join (
	select 
		lookupid as accStatusID
		, value as AccStatus 
	from lookup WITH(NOLOCK) 
	where class like 'accStat'
) ODM on e.AccStatID = ODM.accStatusID
left join( 
	select 
		staffid as SalesConsid
		, ISNULL(FirstName,'') + ' ' + IsNull(Surname,'') As SalesConsultant 
	from staff WITH(NOLOCK)
) SC
on e.salesconsid = SC.SalesConsID

LEFT JOIN (
	SELECT 
		entityID
		, Company as [Holding Company] 
	FROM Entity WITH(NOLOCK)
) HC on e.AlternateCompanyID = HC.Entityid
LEFT JOIN (
	SELECT 
		EntityContactID
		, ISNULL(Firstname,'') + ' ' + ISNULL(Surname,'') as [Send Accounts To Contact]
		, Email as [Send Accounts To Email] 
	FROM EntityContact WITH(NOLOCK)
) ECAcc ON E.InvoiceTo = ECAcc.EntityContactID
LEFT JOIN (
	SELECT 
		EntityContactID,
		EntityID,
		ISNULL(firstname,'') + ' ' + ISNULL(surname,'') as [Contact]
	FROM EntityContact WITH(NOLOCK)
) EC ON EC.EntityID = E.EntityID AND EC.EntityContactID = (SELECT TOP 1 EntityContactID FROM EntityContact WITH(NOLOCK) WHERE EntityID = E.EntityID)
LEFT JOIN (SELECT EntityID, COUNT(*) as Notes FROM Notes GROUP BY EntityID) NN
ON NN.EntityID = e.EntityID
WHERE ISNULL(e.Issupplier,0) = 0

GO