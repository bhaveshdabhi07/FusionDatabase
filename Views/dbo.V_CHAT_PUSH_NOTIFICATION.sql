SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_CHAT_PUSH_NOTIFICATION]
AS
select
ic.ChatID,
e.Company,
ec.FirstName +' '+ec.Surname as Contact,
ic.DocID,
ic.ChatTo,
uu.Firstname +' '+uu.Surname as ChatToName,
ic.LinkToSection,
ic.ChatDescription,
u.FirstName +' '+u.Surname as ChatByName,
(select ChatDescription from InternalChat where ChatID = ic.ReplyChatID) as ReplyChatDescription
from InternalChat ic
join Users u on ic.ChatBy = u.UserID
left join Entity e on ic.EntityID = e.EntityID
left join EntityContact ec on ic.EntityContactID = ec.EntityContactID
left join Users uu on ic.ChatTo = uu.UserID
GO