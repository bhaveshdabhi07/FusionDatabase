CREATE TABLE [dbo].[StaffProjects] (
  [StaffProjectID] [int] IDENTITY,
  [StaffID] [int] NOT NULL,
  [ProjectID] [int] NOT NULL,
  [Status] [int] NULL,
  [Comments] [varchar](1000) NULL,
  PRIMARY KEY CLUSTERED ([StaffProjectID])
)
ON [PRIMARY]
GO