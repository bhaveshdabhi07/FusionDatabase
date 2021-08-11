CREATE TABLE [dbo].[SnifferEmailLinks] (
  [snifferEmailID] [int] IDENTITY,
  [emailGoesIntoID] [int] NULL,
  [StaffID] [int] NULL,
  [EntityID] [int] NULL,
  [emailComesFromID] [int] NULL,
  CONSTRAINT [PK_SnifferEmailLinks] PRIMARY KEY CLUSTERED ([snifferEmailID])
)
ON [PRIMARY]
GO