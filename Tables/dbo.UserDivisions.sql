CREATE TABLE [dbo].[UserDivisions] (
  [UserDivisionID] [int] IDENTITY NOT FOR REPLICATION,
  [UserID] [int] NULL,
  [DivisionID] [int] NULL,
  [IsDefault] [bit] NULL,
  CONSTRAINT [PK_UserDivisions] PRIMARY KEY CLUSTERED ([UserDivisionID])
)
ON [PRIMARY]
GO