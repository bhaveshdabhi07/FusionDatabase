CREATE TABLE [dbo].[ImportSettingMaster] (
  [ImportTitle] [varchar](500) NOT NULL,
  [ExcelFile] [varchar](500) NULL,
  [Worksheet] [varchar](500) NULL,
  PRIMARY KEY CLUSTERED ([ImportTitle])
)
ON [PRIMARY]
GO