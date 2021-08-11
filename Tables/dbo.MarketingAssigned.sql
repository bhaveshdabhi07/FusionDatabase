CREATE TABLE [dbo].[MarketingAssigned] (
  [MarketingAssignID] [int] IDENTITY,
  [EntityContactID] [int] NULL,
  [MarketingID] [int] NULL,
  [AssignDate] [datetime] NULL,
  [AssignedByID] [int] NULL,
  CONSTRAINT [PK_MarketingAssigned] PRIMARY KEY CLUSTERED ([MarketingAssignID])
)
ON [PRIMARY]
GO