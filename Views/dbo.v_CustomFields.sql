SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[v_CustomFields]
AS
SELECT DISTINCT
	L.LookupID AS [GroupID]
	,L.Value AS [UdGroup]
	,LL.LinkLookupID AS [SubGroupID]
	,LL.Value AS [UdSubGroup]
	,UDF.CustomFieldID
	,UDF.FieldName
	,CFF.FormName
FROM LinkLookup LL
LEFT JOIN Lookup L ON LL.LinkedTo = L.LookupID AND L.class = 'udgroups'
LEFT JOIN CustomFields UDF ON UDF.SubGroupID = LL.LinkLookupID AND LL.Class='udfsubgroup'
LEFT JOIN CustomFieldForms CFF ON CFF.FormID = UDF.FormName
GO