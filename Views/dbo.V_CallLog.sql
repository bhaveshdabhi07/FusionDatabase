SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE view  [dbo].[V_CallLog] 
as 
--Calls
SELECT   CL.*, u.FirstName + '' +u.Surname as Username,l.Value as CallType,lo.Value as BusinessResult, co.Value as CallOrigin, cm.Value as ContactMethod
FROM CallLog CL
LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC ON  CL.EntityContactID = EC.entityContactID
LEFT JOIN Lookup L ON CL.CallTypeID = L.LookupID
LEFT JOIN Lookup LO ON CL.BusResID = LO.LookupID
LEFT JOIN Lookup co ON cl.CallTypeID = co.LookupID
LEFT JOIN Lookup cm ON cl.ContactMethodID = cm.LookupID
LEFT JOIN entity ON entity.EntityID = EC.EntityID
left join users u on u.UserID = cl.UserID
Where ISNULL(entity.IsSupplier, 0) <> 1
GO