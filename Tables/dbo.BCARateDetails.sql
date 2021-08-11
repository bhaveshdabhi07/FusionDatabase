CREATE TABLE [dbo].[BCARateDetails] (
  [BCARateDetailID] [int] NOT NULL,
  [IndexingNormal] [money] NULL,
  [TypingNormal] [money] NULL,
  [LegalNormal] [money] NULL,
  [PartnerRateExpert] [money] NULL,
  [SpecialRateExpert] [money] NULL,
  [EngineerExpert] [money] NULL,
  [RateMonth] [datetime] NULL,
  [Active] [bit] NULL,
  [NickName] [varchar](50) NULL,
  [PartnerRateNormal] [money] NULL,
  [SpecialRateNormal] [money] NULL,
  [EngineerNormal] [money] NULL,
  [AssistantNormal] [money] NULL,
  [AdminAssNormal] [money] NULL,
  [IdentificationNormal] [money] NULL
)
ON [PRIMARY]
GO