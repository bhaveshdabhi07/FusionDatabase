CREATE TABLE [dbo].[Forms] (
  [FormID] [bigint] IDENTITY,
  [FormName] [varchar](500) NULL,
  [Caption] [varchar](500) NULL,
  [GroupName] [varchar](100) NULL,
  [TableName] [varchar](50) NULL,
  [PrimaryKey] [varchar](50) NULL,
  CONSTRAINT [PK_Forms] PRIMARY KEY CLUSTERED ([FormID])
)
ON [PRIMARY]
GO