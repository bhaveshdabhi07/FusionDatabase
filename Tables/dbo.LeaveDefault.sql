CREATE TABLE [dbo].[LeaveDefault] (
  [LeaveDefaultID] [int] IDENTITY,
  [HoursPerDay] [int] NULL,
  [CalcLeave] [float] NULL,
  [Increment] [int] NULL,
  [MaxDays] [int] NULL,
  [LeaveStartDate] [smalldatetime] NULL,
  [StudyLeave] [int] NULL,
  [FamilyLeave] [int] NULL,
  [SickLeave] [int] NULL,
  [CasualLeave] [float] NULL,
  CONSTRAINT [PK_LeaveDefault_1] PRIMARY KEY CLUSTERED ([LeaveDefaultID])
)
ON [PRIMARY]
GO