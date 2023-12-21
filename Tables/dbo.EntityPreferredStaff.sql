CREATE TABLE [dbo].[EntityPreferredStaff] (
  [EntityPreferredStaffID] [int] IDENTITY,
  [EntityID] [int] NOT NULL,
  [StaffID] [int] NOT NULL,
  CONSTRAINT [PK_EntityPreferredStaff] PRIMARY KEY CLUSTERED ([EntityPreferredStaffID])
)
ON [PRIMARY]
GO