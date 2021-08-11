CREATE TABLE [dbo].[RecurringActions] (
  [RecurringActionID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [ActionType] [varchar](50) NULL,
  [ActionInterval] [varchar](50) NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [ActionForID] [int] NULL,
  [DivisionID] [int] NULL,
  [Subject] [varchar](500) NULL,
  [Descr] [varchar](500) NULL,
  [addedbyid] [int] NULL,
  [DateAdded] [datetime] NULL,
  [ActionStartTime] [datetime] NULL,
  [ActionEndTime] [datetime] NULL,
  [IncrementDate] [datetime] NULL,
  [Increment] [int] NULL,
  [IncrementDay] [varchar](50) NULL,
  [Ocurrence] [int] NULL,
  [IncrementDayName] [varchar](50) NULL,
  [IncrementMonth] [varchar](50) NULL,
  [ExcludePublicHoliday] [bit] NULL,
  [PriceCategoryID] [int] NULL,
  [Location] [varchar](500) NULL,
  CONSTRAINT [PK_RecurringActions] PRIMARY KEY CLUSTERED ([RecurringActionID])
)
ON [PRIMARY]
GO