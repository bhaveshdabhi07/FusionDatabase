CREATE TABLE [dbo].[PayATReport] (
  [PayID] [int] IDENTITY,
  [DateCreated] [datetime] NULL,
  [IsSent] [bit] NULL,
  [WeekDays] [varchar](50) NULL,
  [WeekDate] [varchar](50) NULL,
  [DateSent] [datetime] NULL
)
ON [PRIMARY]
GO