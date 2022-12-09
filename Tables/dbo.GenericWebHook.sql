CREATE TABLE [dbo].[GenericWebHook] (
  [WebHookID] [int] IDENTITY,
  [IntegrationDescription] [varchar](5000) NULL,
  [IsEnabled] [bit] NULL DEFAULT (1),
  [UserModuleID] [int] NULL,
  [StatusID] [int] NULL,
  [APIEndPoint] [varchar](5000) NULL
)
ON [PRIMARY]
GO