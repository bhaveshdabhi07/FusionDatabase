CREATE TABLE [dbo].[RememberClaims] (
  [ID] [int] IDENTITY,
  [UserID] [int] NULL,
  [ClaimOrder] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [ClaimString] [nvarchar](max) NULL,
  CONSTRAINT [PK_RememberClaims] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO