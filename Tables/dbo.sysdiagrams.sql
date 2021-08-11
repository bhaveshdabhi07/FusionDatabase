CREATE TABLE [dbo].[sysdiagrams] (
  [name] [nvarchar](128) NOT NULL,
  [principal_id] [int] NOT NULL,
  [diagram_id] [int] IDENTITY,
  [version] [int] NULL,
  [definition] [varbinary](1) NULL,
  PRIMARY KEY CLUSTERED ([diagram_id])
)
ON [PRIMARY]
GO