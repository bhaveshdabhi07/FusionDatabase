CREATE TABLE [dbo].[StaffLanguage] (
  [StaffLanguageId] [int] IDENTITY,
  [StaffDetailId] [int] NULL,
  [LanguageId] [int] NULL,
  CONSTRAINT [PK_StaffLanguage] PRIMARY KEY CLUSTERED ([StaffLanguageId])
)
ON [PRIMARY]
GO