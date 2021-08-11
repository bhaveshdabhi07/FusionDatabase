CREATE TABLE [dbo].[BusinessUnitNote] (
  [ID] [int] IDENTITY,
  [NoticeID] [int] NOT NULL,
  [JobDepartmentID] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO