CREATE TABLE [dbo].[LeaveType] (
  [LeaveTypeID] [int] IDENTITY NOT FOR REPLICATION,
  [LeaveType] [nvarchar](255) NULL,
  [cr] [int] NULL,
  [IsStd] [bit] NULL,
  [Period] [int] NULL,
  [Disabled] [bit] NULL,
  [Color] [nvarchar](max) NULL,
  CONSTRAINT [PK_LeaveType] PRIMARY KEY CLUSTERED ([LeaveTypeID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO