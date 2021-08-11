CREATE TABLE [dbo].[StaffContinualPerformance] (
  [ContinualPerformanceID] [int] IDENTITY,
  [AddedBy] [int] NULL,
  [From] [int] NULL,
  [Type] [int] NULL,
  [Description] [nvarchar](max) NULL,
  [StaffID] [int] NULL,
  [DateAdded] [datetime] NULL,
  CONSTRAINT [PK_StaffContinualPerformance] PRIMARY KEY CLUSTERED ([ContinualPerformanceID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO