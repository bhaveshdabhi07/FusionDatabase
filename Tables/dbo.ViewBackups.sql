CREATE TABLE [dbo].[ViewBackups] (
  [ViewID] [int] IDENTITY NOT FOR REPLICATION,
  [Class] [nvarchar](100) NULL,
  [FriendlyName] [nvarchar](50) NULL,
  [View] [ntext] NULL,
  [IsDefault] [bit] NULL,
  [LastUpdated] [datetime] NULL,
  [Executed] [bit] NULL,
  [ExecuteOnStartUp] [bit] NULL,
  [LastUpdatedBy] [int] NULL,
  [ComputerName] [varchar](250) NULL,
  [WindowsUserName] [varchar](250) NULL,
  [BackupDate] [datetime] NULL,
  [BackupBy] [int] NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO