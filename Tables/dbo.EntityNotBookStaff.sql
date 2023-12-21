CREATE TABLE [dbo].[EntityNotBookStaff] (
  [EntityNotBookStaffID] [int] IDENTITY,
  [EntityID] [int] NOT NULL,
  [StaffID] [int] NOT NULL,
  CONSTRAINT [PK_EntityNotBookStaff] PRIMARY KEY CLUSTERED ([EntityNotBookStaffID])
)
ON [PRIMARY]
GO