CREATE TABLE [dbo].[StaffOnboardPositionMapping] (
  [StaffPositionMappingID] [int] IDENTITY,
  [StaffDetailID] [int] NULL,
  [OnboardPositionID] [int] NULL,
  CONSTRAINT [PK_StaffOnboardPositionMapping] PRIMARY KEY CLUSTERED ([StaffPositionMappingID])
)
ON [PRIMARY]
GO