SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_LOYALTY_LIST]
as
select 
	loy.LoyaltyID,
	loy.EntityID,
	ent.Company,
	loy.ContactID,
	usr.FirstName+' '+usr.Surname as ContactName,
	LOY.DocID,
	loy.DocDate,
	loy.Amount,
	loy.Points,
	loy.Voucher,
	loy.Redeemed
from loyalty loy
left join Entity ent
on loy.EntityID = ent.EntityID
left join Users usr
on loy.ContactID = usr.UserID
GO