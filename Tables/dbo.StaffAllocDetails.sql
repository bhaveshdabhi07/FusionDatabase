CREATE TABLE [dbo].[StaffAllocDetails] (
  [StaffAllocID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [StaffDevelopmentID] [int] NULL,
  CONSTRAINT [PK_StaffAllocDetails] PRIMARY KEY CLUSTERED ([StaffAllocID])
)
ON [PRIMARY]
GO