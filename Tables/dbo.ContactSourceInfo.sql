CREATE TABLE [dbo].[ContactSourceInfo] (
  [ContactSourceInfoID] [int] IDENTITY,
  [IsDefault] [bit] NULL,
  [Server] [varchar](50) NULL,
  [Database] [varchar](50) NULL,
  [Table] [varchar](50) NULL,
  [IdentityField] [varchar](50) NULL,
  [FirstnameField] [varchar](50) NULL,
  [LastnameField] [varchar](50) NULL,
  [EmailField] [varchar](50) NULL,
  [Description] [varchar](100) NULL,
  PRIMARY KEY CLUSTERED ([ContactSourceInfoID])
)
ON [PRIMARY]
GO