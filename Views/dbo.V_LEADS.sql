SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_LEADS]
AS
Select leadid
,Company
,Firstname
,Lastname
,phone1
,phone2
,cell
,Email
,Possibilty
,Amount
,LeadStatus
,lo.Value As [Status]
,Convert(Varchar, LastDate,111) as [LastContactDate]
,Convert(Varchar, NextDate,111) as [NextContactDate]
,NextActionID, lo1.Value As [LeadNextAction]
,LeadFromID, lo2.Value As [LeadFrom]
,DivisionID
,PositionID
,IndustryID
,RegionID
,DealTypeID
,AgentID
,SubSalesConsultantID
,ReoccurringAmount
,CommPerc1
,CommPerc2
,Products
,Address1,Address2,Address3
From Lead l  
left join  (select lookupid, Value from lookup) lo  on lo.lookupid = l.LeadStatus
left join  (select lookupid, Value from lookup where class ='LeadNextAction') lo1  on lo1.lookupid = l.NextActionID
left join  (select lookupid, Value from lookup where class ='LeadFrom') lo2  on lo2.lookupid = l.LeadFromID

GO