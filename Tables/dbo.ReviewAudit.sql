CREATE TABLE [dbo].[ReviewAudit] (
  [ReviewID] [int] IDENTITY,
  [ReviewDetailsID] [int] NULL,
  [ReviewDate] [datetime] NULL,
  [StaffID] [int] NULL,
  [ReviewerID] [int] NULL,
  [Comments] [varchar](50) NULL,
  CONSTRAINT [PK_ReviewAudit] PRIMARY KEY CLUSTERED ([ReviewID])
)
ON [PRIMARY]
GO