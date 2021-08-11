CREATE TABLE [dbo].[ProjectSLA] (
  [ProjSLAID] [int] IDENTITY,
  [projectID] [int] NULL,
  [MonthINT] [int] NULL,
  [StartDate] [datetime] NULL,
  [Hours] [float] NULL,
  CONSTRAINT [PK_ProjectSLA] PRIMARY KEY CLUSTERED ([ProjSLAID])
)
ON [PRIMARY]
GO