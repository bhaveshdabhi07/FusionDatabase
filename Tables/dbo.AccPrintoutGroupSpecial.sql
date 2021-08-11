CREATE TABLE [dbo].[AccPrintoutGroupSpecial] (
  [PrintoutGroupID] [int] IDENTITY,
  [DocType] [varchar](100) NULL,
  [GroupName] [varchar](100) NULL,
  [PrintOutSpecialID] [int] NULL,
  CONSTRAINT [PK_AccPrintoutGroupSpecial] PRIMARY KEY CLUSTERED ([PrintoutGroupID])
)
ON [PRIMARY]
GO