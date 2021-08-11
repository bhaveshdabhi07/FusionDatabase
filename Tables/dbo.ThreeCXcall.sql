CREATE TABLE [dbo].[ThreeCXcall] (
  [UserID] [int] NOT NULL,
  [Direction] [varchar](500) NOT NULL,
  [Active] [bit] NOT NULL,
  [CallID] [int] NOT NULL,
  [PhoneNumber] [varchar](500) NULL,
  [StartTime] [datetime] NULL,
  [EndTime] [datetime] NULL
)
ON [PRIMARY]
GO