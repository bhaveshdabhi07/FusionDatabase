CREATE TABLE [dbo].[PerformanceMgmtDocuments] (
  [ID] [int] IDENTITY,
  [NavID] [int] NULL,
  [Name] [nvarchar](500) NULL,
  [DataLinked] [datetime] NOT NULL,
  [Description] [varchar](max) NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_PerformanceMgmtDocuments] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO