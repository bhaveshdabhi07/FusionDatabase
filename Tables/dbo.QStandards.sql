CREATE TABLE [dbo].[QStandards] (
  [QStandardsID] [int] IDENTITY,
  [Qualificationid] [int] NULL,
  [unitstandardid] [int] NULL,
  CONSTRAINT [PK_QStandards] PRIMARY KEY CLUSTERED ([QStandardsID])
)
ON [PRIMARY]
GO