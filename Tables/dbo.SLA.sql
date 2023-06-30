CREATE TABLE [dbo].[SLA] (
  [SLAID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [HoursPerMonth] [float] NULL,
  [HoursExpireAfter] [float] NULL,
  [SLAResourceTypeID] [int] NULL,
  [IsAllProjects] [bit] NULL,
  [IsAllTaskTypes] [bit] NULL,
  [SLADescription] [varchar](250) NULL,
  [MultiBillingLineID] [int] NULL,
  CONSTRAINT [PK_SLA] PRIMARY KEY CLUSTERED ([SLAID])
)
ON [PRIMARY]
GO