CREATE TABLE [dbo].[SaveSearchForm] (
  [SaveSearchFormID] [int] IDENTITY,
  [UserID] [int] NULL,
  [FormName] [varchar](50) NULL,
  [FriendlyName] [varchar](50) NULL,
  [IsDefault] [bit] NULL,
  [isMain] [bit] NULL,
  [Userange] [bit] NULL,
  CONSTRAINT [PK_SaveSearchForm] PRIMARY KEY CLUSTERED ([SaveSearchFormID])
)
ON [PRIMARY]
GO