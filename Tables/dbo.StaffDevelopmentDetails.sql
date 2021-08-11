CREATE TABLE [dbo].[StaffDevelopmentDetails] (
  [StaffDevelopmentID] [int] IDENTITY,
  [Description] [varchar](300) NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Planned] [varchar](50) NULL,
  [Complete] [bit] NULL,
  CONSTRAINT [PK_StaffDevelopmentDetails] PRIMARY KEY CLUSTERED ([StaffDevelopmentID])
)
ON [PRIMARY]
GO