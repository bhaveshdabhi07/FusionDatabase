CREATE TABLE [dbo].[StaffPayIncrease] (
  [StaffPayIncreaseID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [OldTFCE] [decimal] NULL,
  [Percentil50th] [decimal] NULL,
  [NewTFCECompRatio] [decimal](18, 2) NULL,
  [NewTFCE] [decimal] NULL,
  [IncreasedPercentage] [decimal](18, 2) NULL,
  [DateCaptured] [datetime] NULL,
  [DateApproved] [datetime] NULL,
  [CapturedByUserID] [int] NULL,
  [ApprovedByUserID] [int] NULL,
  [IsApproved] [int] NULL,
  [CommentId] [int] NULL,
  [OLDApprovedTFCE] [decimal] NULL,
  [NewProposedTFCE] [decimal] NULL,
  [OLDIncreasedPerc] [decimal] NULL,
  [AdditionalComments] [nvarchar](max) NULL,
  CONSTRAINT [PK_StaffPayIncrease] PRIMARY KEY CLUSTERED ([StaffPayIncreaseID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO