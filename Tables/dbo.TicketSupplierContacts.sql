CREATE TABLE [dbo].[TicketSupplierContacts] (
  [TicketSupplierContactID] [int] IDENTITY,
  [EntityContactID] [int] NOT NULL,
  [TicketID] [int] NOT NULL,
  CONSTRAINT [PK_TicketSupplierContacts] PRIMARY KEY CLUSTERED ([TicketSupplierContactID])
)
ON [PRIMARY]
GO