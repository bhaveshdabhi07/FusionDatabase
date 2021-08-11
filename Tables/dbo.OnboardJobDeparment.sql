CREATE TABLE [dbo].[OnboardJobDeparment] (
  [OnboardJobDepID] [int] IDENTITY,
  [DepartmentName] [varchar](5000) NULL,
  [Description] [nvarchar](max) NULL,
  [LogoFileName] [varchar](5000) NULL,
  [IsActive] [bit] NULL,
  [DivisionID] [int] NULL,
  [EntityID] [int] NULL,
  [ProjectID] [int] NULL,
  [ModuleID] [int] NULL,
  [SiteManagerID] [int] NULL,
  CONSTRAINT [PK_OnboardJobDeparment] PRIMARY KEY CLUSTERED ([OnboardJobDepID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO