CREATE TABLE [dbo].[Details_Email] (
  [DetailID] [int] IDENTITY,
  [ID] [int] NULL,
  [Status] [int] NULL,
  [DateCreated] [datetime] NULL CONSTRAINT [DF_Details_Email_DateCreated] DEFAULT (getdate()),
  CONSTRAINT [PK_Details_Email] PRIMARY KEY CLUSTERED ([DetailID])
)
ON [PRIMARY]
GO