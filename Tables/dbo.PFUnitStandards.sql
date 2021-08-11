CREATE TABLE [dbo].[PFUnitStandards] (
  [PFUnitStandardsID] [int] IDENTITY,
  [PFLearnProgramID] [int] NULL,
  [SAQAUSID] [varchar](50) NULL,
  [UnitStandardID] [int] NULL,
  CONSTRAINT [PK_PFUnitStandards] PRIMARY KEY CLUSTERED ([PFUnitStandardsID])
)
ON [PRIMARY]
GO