CREATE TABLE [dbo].[BusinessCategoryHistory] (
  [IDBuscat] [int] IDENTITY,
  [Formname] [varchar](50) NOT NULL,
  [ChangedFrom] [int] NOT NULL,
  [ChangedTo] [int] NOT NULL,
  [ChangedBy] [int] NOT NULL,
  [Datechanged] [datetime] NOT NULL CONSTRAINT [DF_BusinessCategoryHistory_Datechanged] DEFAULT (getdate()),
  CONSTRAINT [PK_BusinessCategoryHistory] PRIMARY KEY CLUSTERED ([IDBuscat])
)
ON [PRIMARY]
GO