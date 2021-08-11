CREATE TABLE [dbo].[NoticeStaff] (
  [NoticeStaffID] [int] IDENTITY,
  [NoticeID] [int] NULL,
  [StaffID] [int] NULL,
  CONSTRAINT [PK_NoticeStaff] PRIMARY KEY CLUSTERED ([NoticeStaffID])
)
ON [PRIMARY]
GO