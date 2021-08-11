CREATE TABLE [dbo].[SLAProject] (
  [SLAProjectID] [int] IDENTITY,
  [SLAID] [int] NULL,
  [ProjectID] [int] NULL,
  CONSTRAINT [PK_SLAProject] PRIMARY KEY CLUSTERED ([SLAProjectID])
)
ON [PRIMARY]
GO