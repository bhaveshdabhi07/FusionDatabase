CREATE TABLE [dbo].[CallContact] (
  [AdvancedCallID] [int] IDENTITY,
  [EntityContactID] [int] NULL,
  [CallID] [int] NULL,
  CONSTRAINT [PK_CallContact] PRIMARY KEY CLUSTERED ([AdvancedCallID])
)
ON [PRIMARY]
GO