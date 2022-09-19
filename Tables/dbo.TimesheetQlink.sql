CREATE TABLE [dbo].[TimesheetQlink] (
  [TimesheetQlinkID] [int] IDENTITY,
  [UserID] [int] NOT NULL,
  [EntityID] [int] NOT NULL,
  [ProjectID] [int] NOT NULL,
  [StartDate] [datetime] NOT NULL,
  [EndDate] [datetime] NOT NULL,
  [DateSent] [datetime] NOT NULL,
  CONSTRAINT [PK_TimesheetQlink] PRIMARY KEY CLUSTERED ([TimesheetQlinkID])
)
ON [PRIMARY]
GO