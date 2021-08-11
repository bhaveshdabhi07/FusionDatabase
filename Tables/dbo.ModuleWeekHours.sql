CREATE TABLE [dbo].[ModuleWeekHours] (
  [WeekHourID] [int] IDENTITY,
  [ModuleID] [int] NOT NULL,
  [StartDate] [datetime] NOT NULL,
  [EndDate] [datetime] NOT NULL,
  [Hours] [decimal](18, 6) NOT NULL,
  CONSTRAINT [PK_ProjectWeekHours] PRIMARY KEY CLUSTERED ([WeekHourID])
)
ON [PRIMARY]
GO