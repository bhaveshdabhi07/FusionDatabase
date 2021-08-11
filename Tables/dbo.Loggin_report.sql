CREATE TABLE [dbo].[Loggin_report] (
  [ID] [int] IDENTITY,
  [UserID] [int] NULL,
  [Date] [datetime] NULL,
  [Version] [varchar](50) NULL,
  [LoginReport] [varchar](50) NULL,
  [LoginSystem] [varchar](50) NULL,
  CONSTRAINT [PK_Loggin_report] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO