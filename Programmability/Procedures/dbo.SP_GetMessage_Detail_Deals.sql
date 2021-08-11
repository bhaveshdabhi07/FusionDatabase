SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE Procedure [dbo].[SP_GetMessage_Detail_Deals] (
@StaffID int,
@Type int)
AS
--DECLARE @StaffID int
--SET @StaffID = 1
--Created by         :      Freddy Schlechter
--Created date             :      2019/06/27 19:26
--Last modified by   :      Bhavesh Dabhi
--Last modified            :       2019/09/06 13:00
BEGIN
SELECT DISTINCT
LD.LeadID,
E.Company AS [CompanyName],
EC.FirstName + ' ' + EC.Surname AS [ContactName],
LD.LeadName AS [LeadName],
L.Value AS [LeadStatus],
(select StatusColor from StatusViewColumn where ClassType = 'dealstatus' AND isListStatus = 1 AND StatusID = LD.StatusID AND (UserID = u.UserID OR RoleID = u.UserlevelID)) as [StatusColor]
From LeadDetails LD
Left Join Entity E
ON LD.EntityID = E.EntityID
Left Join EntityContact EC
ON LD.EntityContactID = EC.EntityContactID
Left Join Lookup L
ON LD.StatusID = L.LookupID AND L.Class = 'DealStatus'
Left Join LeadStatusLog LS
ON LD.LeadID = LS.LeadID
left join Users u on LD.SalesConsID = u.StaffID 
WHERE isnull(LD.Converted,0) = 0
AND LD.isDeal = 1
AND LD.SalesConsID = @StaffID
AND ((@Type = 1 AND (isnull(L.Value ,'New') like '%new%' OR L.Value like '%open%')) OR
(@Type = 2 AND isnull(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,LS.[Date])  < dateAdd(hour,-1, getdate())))
END
GO