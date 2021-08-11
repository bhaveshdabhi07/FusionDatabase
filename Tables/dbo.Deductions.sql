CREATE TABLE [dbo].[Deductions] (
  [DeductionID] [int] IDENTITY NOT FOR REPLICATION,
  [PayID] [int] NULL,
  [Month] [datetime] NULL,
  [Description] [varchar](30) NULL,
  [Notes] [varchar](70) NULL,
  [Amount] [money] NULL,
  CONSTRAINT [PK_Deductions] PRIMARY KEY CLUSTERED ([DeductionID])
)
ON [PRIMARY]
GO