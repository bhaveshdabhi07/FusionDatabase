CREATE TABLE [dbo].[Staff_PendingApproval] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NOT NULL,
  [IsSentApprover] [bit] NULL,
  [IsSentStaff] [bit] NULL,
  [Status] [nvarchar](max) NULL,
  CONSTRAINT [PK_Staff_PendingApproval] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO