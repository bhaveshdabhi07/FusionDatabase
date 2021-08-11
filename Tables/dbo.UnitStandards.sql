CREATE TABLE [dbo].[UnitStandards] (
  [UnitStandardsID] [int] IDENTITY,
  [programID] [int] NULL,
  [lookupid] [int] NULL,
  [value] [char](10) NULL,
  CONSTRAINT [PK_UnitStandards] PRIMARY KEY CLUSTERED ([UnitStandardsID])
)
ON [PRIMARY]
GO