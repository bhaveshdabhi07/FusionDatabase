CREATE TABLE [dbo].[CustomLabels] (
  [ID] [int] IDENTITY NOT FOR REPLICATION,
  [FormName] [varchar](50) NULL,
  [Class] [varchar](50) NULL,
  [Value] [varchar](50) NULL
)
ON [PRIMARY]
GO