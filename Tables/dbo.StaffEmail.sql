CREATE TABLE [dbo].[StaffEmail] (
  [StaffEmailID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [isSent] [bit] NULL,
  CONSTRAINT [PK_StaffEmail] PRIMARY KEY CLUSTERED ([StaffEmailID])
)
ON [PRIMARY]
GO