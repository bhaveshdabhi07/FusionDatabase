CREATE TABLE [dbo].[TripCrewMembers] (
  [TripCrewMemberID] [int] IDENTITY,
  [TripID] [int] NULL,
  [CrewMemberID] [int] NULL,
  CONSTRAINT [PK_TripCrewMembers] PRIMARY KEY CLUSTERED ([TripCrewMemberID])
)
ON [PRIMARY]
GO