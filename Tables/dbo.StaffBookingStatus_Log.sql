CREATE TABLE [dbo].[StaffBookingStatus_Log] (
  [LogID] [int] IDENTITY,
  [StaffCalendarID] [int] NULL,
  [OldStatusID] [int] NULL,
  [NewStatusID] [int] NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  [Reason] [varchar](1000) NULL,
  CONSTRAINT [PK_StaffBookingStatus_Log] PRIMARY KEY CLUSTERED ([LogID])
)
ON [PRIMARY]
GO