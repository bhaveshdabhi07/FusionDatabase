CREATE TABLE [dbo].[AccPrintoutGroup] (
  [PrintoutGroupID] [int] IDENTITY,
  [DocType] [varchar](100) NULL,
  [GroupName] [varchar](100) NULL,
  [PrintoutColumnID] [int] NULL,
  [PrintOutSpecialID] [int] NULL,
  CONSTRAINT [PK_AccPrintoutGroup] PRIMARY KEY CLUSTERED ([PrintoutGroupID])
)
ON [PRIMARY]
GO