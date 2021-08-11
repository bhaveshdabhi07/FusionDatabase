CREATE TABLE [dbo].[UnSuccessfulStatusLink] (
  [USStatusLinkID] [int] IDENTITY,
  [InterviewBoardID] [int] NULL,
  [InterviewStatusID] [int] NULL,
  CONSTRAINT [PK_UnSuccessfulStatusLink] PRIMARY KEY CLUSTERED ([USStatusLinkID])
)
ON [PRIMARY]
GO