CREATE TABLE [dbo].[OpportunitiesContacts] (
  [OpportunitiesContactsID] [int] IDENTITY,
  [OpportunityID] [int] NULL,
  [ContactID] [int] NULL,
  CONSTRAINT [PK_OpportunitiesContacts] PRIMARY KEY CLUSTERED ([OpportunitiesContactsID])
)
ON [PRIMARY]
GO