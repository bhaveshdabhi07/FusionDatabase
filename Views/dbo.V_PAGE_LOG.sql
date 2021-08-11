SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE View [dbo].[V_PAGE_LOG]
AS
select pl.PageAccessLogID,usr.UserID,usr.FirstName+' '+usr.Surname as Username,um.UserModuleId,um.ModuleName,ump.UserModulePermissionId,ump.Label as Page,pl.DateTime as AccessDateTime from  PageAccessLog pl
join Users usr
on pl.UserID=usr.UserID
join UserModulePermission ump
on pl.UserModulePermissionID = ump.UserModulePermissionId
join UserModule um
on ump.UserModuleId = um.UserModuleId
GO