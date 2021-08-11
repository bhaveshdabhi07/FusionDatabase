SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE View [dbo].[V_B2BClient_List]

as

select	

bc.ClientID,
 bc.ClientName,
bc.RegistrationNumber,
bc.AccountNumber,
 bc.Website,
 bc.Telephone,
 bc.ResponsiblePerson,
 bc.SurName,
 bc.City,
 bc.Country,
 ll.Value as CityName,
 l.Value as CountryName,
 bc.ContactNumber, 
 bc.Email,
 bc.CreatedDate,
 bc.Status,
 st.Value as StatusName
  from B2BClients bc
  left join Lookup st on bc.Status = st.LookupID
  left join lookup l on bc.Country = l.LookupID
  left join lookup ll on bc.City = ll.LookupID

GO