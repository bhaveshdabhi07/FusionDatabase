CREATE TABLE [dbo].[MobileApp_JobTechnicianRatings] (
  [JobID] [int] NOT NULL,
  [TechnicianID] [int] NOT NULL,
  [Rating] [int] NOT NULL,
  [DateRated] [datetime] NULL,
  PRIMARY KEY CLUSTERED ([JobID])
)
ON [PRIMARY]
GO