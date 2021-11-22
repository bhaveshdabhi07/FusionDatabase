CREATE TABLE [dbo].[MachineDetailLog] (
  [MachineDetailLogID] [int] IDENTITY,
  [MachineID] [int] NULL,
  [Type] [nvarchar](50) NULL,
  [OldValue] [nvarchar](max) NULL,
  [NewValue] [nvarchar](max) NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_MachineDetailLog] PRIMARY KEY CLUSTERED ([MachineDetailLogID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO