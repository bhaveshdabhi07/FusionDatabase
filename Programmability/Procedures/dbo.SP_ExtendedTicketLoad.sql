SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_ExtendedTicketLoad] @EntityID int 
AS 
DECLARE @SettingValue as varchar(max)
SET @SettingValue = (Select TOP 1 SettingValue from SystemSetting where SettingName = 'CLAIM_TAXTYPEID')

--Ticket Machine Details
select  m.MachineConfigID as ID,m.MachineNumber + ' -  ' + m.MachineDescription as Name from MachineDetails m 
where m.EntityID=@EntityID
order by Name

--Assigned To
select staff.StaffID as ID,staff.Firstname + ' ' + staff.Surname as Name from Staff staff
where staff.isTicketManager = 'true' and staff.isActive = 'true'
Order By Name

--Staff To
select staff.StaffID as ID,staff.Firstname + ' ' + staff.Surname as Name from Staff staff
Order By Name

--Division Details
select lkp.LookupID as ID,lkp.Value as Name from Lookup lkp
join UserDivisions usrdiv
on lkp.LookupID = usrdiv.DivisionID
where lkp.Class = 'divisions'

--Curreny Detail
select Top 1 ex.Currency from ExchangeRates ex
Where ex.IsDefault ='true'

--Tax Details
IF @SettingValue is not null and @SettingValue != ''
BEGIN
	Select ISNULL(TaxPercentage, 0) from AccTaxType where TaxTypeID = CONVERT(int, @SettingValue)
END
ELSE
BEGIN
	Select ISNULL(TaxPercentage, 0) from AccTaxType where  IsDefault = 'true'
END

--Tax Type Details
IF @SettingValue is not null and @SettingValue != ''
BEGIN
	Select ISNULL(TaxTypeID, 0) from AccTaxType where TaxTypeID = CONVERT(int, @SettingValue)
END
ELSE
BEGIN
	Select ISNULL(TaxTypeID, 0) from AccTaxType where  IsDefault = 'true'
END

--ROE Details
select ISNULL(er.Rate, 0) from ExchangeRates er where er.IsDefault = 'true'


--Ticket Type Details
select lookup.LookupID as ID,lookup.Value as Name from Lookup lookup
where lookup.Class = 'TicketType'
Order by Name

--Problem Type Details
select lookup.LookupID as ID,lookup.Value as Name from Lookup lookup
where lookup.Class = 'ProblemType'
Order by Name

--Ticket Severity Details
select lookup.LookupID as ID,lookup.Value as Name from Lookup lookup
where lookup.Class = 'TicketSeverity'
Order by Name

--address type Details
select lookup.LookupID as ID,lookup.Value as Name from Lookup lookup
where lookup.Class = 'addresstype'
Order by Name

--country Details
select lookup.LookupID as ID,lookup.Value as Name from Lookup lookup
where lookup.Class = 'country'
Order by Name

--regions Details
select lookup.LookupID as ID,lookup.Value as Name from Lookup lookup
where lookup.Class = 'regions'
Order by Name

--city Details
select lookup.LookupID as ID,lookup.Value as Name from Lookup lookup
where lookup.Class = 'city'
Order by Name

--Billing Status Details
select lookup.LookupID as ID,lookup.Value as Name from Lookup lookup
where lookup.Class = 'Billing Status'
Order by Name
GO