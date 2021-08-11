CREATE TABLE [dbo].[B2B_DealerContacts] (
  [DealerContactID] [int] IDENTITY NOT FOR REPLICATION,
  [DealerClientID] [int] NULL,
  [FirstName] [varchar](100) NULL,
  [Surname] [varchar](100) NULL,
  [Phone1] [nvarchar](50) NULL,
  [Cell] [nvarchar](50) NULL,
  [Email] [nvarchar](250) NULL,
  [JobTitle] [int] NULL,
  [SalesConsID] [int] NULL,
  CONSTRAINT [PK_DealerContactID] PRIMARY KEY CLUSTERED ([DealerContactID])
)
ON [PRIMARY]
GO