SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_USER_DEFINED_FIELDS]
    @EntityID nvarchar(max),
    @FormName VARCHAR(500),
    @FormID INT,
    @IsCustomize bit = 0,
    @GroupID INT = null,
    @SubGroupID INT = null,
    @EnableWebForms bit = 0,
    @UserID INT = null,
    @TempID INT = null,
    @DivisionUserLevelID INT = null,
    @IsDetailsTab bit = 0
AS
BEGIN

DECLARE @GroupIDs TABLE ( GroupID int, UserID int )

;WITH CustomFieldTable AS
(
    SELECT 
        cffv.CustomFieldValueID,
        cffv.EntityID,
        cffv.Value,
        cffv.CustomFieldID,
        cffv.ImagePath,
        cffv.[Signature],
        cffv.tempID,
        cffv.UserSignaturePath,
        cffv.CreatedBy,
        cffv.CreatedDate,
        cffv.ModifiedBy,
        cffv.ModifiedDate,
        cffv.IsVerified,
        cffv.VerifiedDate,
        cffv.VerifiedBy
    FROM CustomFieldValues cffv
    WHERE 
        cffv.EntityID = @EntityID
        AND (cffv.CapturedType = @FormID OR @FormID IS NULL)
        AND @EntityID IS NOT NULL
)

SELECT 
    ss.*,
    cfv.EntityID,
    ISNULL(cfv.Value,'') as FieldValue,
    ISNULL(cfv.ImagePath,'') as ImagePath,
    ISNULL(cfv.[Signature],'') as [Signature],
    cfv.CustomFieldValueID,
    cfv.tempID,
    ISNULL(cfv.UserSignaturePath,'') as UserSignaturePath,

    -- ✅ MULTIPLE DOCUMENTS RETURNED AS:
    -- EntityDocumentID~PublicID,EntityDocumentID~PublicID
    ISNULL(edAgg.DocumentInfo,'') AS ImageDocuments,

    cd.FirstName+' '+cd.Surname as CreatedByName,
    cfv.CreatedDate,
    md.FirstName+' '+md.Surname as ModifiedByName,
    cfv.ModifiedDate,
    ISNULL(cfv.IsVerified,0) as IsVerified,
    vd.FirstName+' '+vd.Surname as VerifiedByName,
    cfv.VerifiedDate

FROM
(
    SELECT 
        l.LookupID as GroupID,
        l.IsVerificationRequired,
        l.Value as GroupName,
        ll.LinkLookupID as SubGroupID,
        ll.Value as SubGroupName,
        cf.CustomFieldID,
        cf.Fieldname,
        cf.FieldType,
        cf.ControlType,
        cf.FieldDescription,
        cf.ListItems,
        cf.qfType,
        ff.formID,
        cf.DoNotPrint,
        ISNULL(cf.SignatureRequired,0) as [SignatureRequired],
        ISNULL(cf.ImageRequired,0) as [ImageRequired],
        ll.IsActive as IsMinimized,
        cf.[Order],
        ISNULL(cf.IsUserSignature,0) as [IsUserSignature],
        cf.DefaultVal,
        ISNULL(cf.IsRequireScan,0) as [IsRequireScan],
        l.IsAllDiv as AlwaysDisplay,
        ISNULL(cf.ShowDefaultImage,0) as [ShowDefaultImage],
        dfed.PublicID [DefaultImagePublicID],
        cf.IsDisplayInDetails
    FROM Lookup l
    JOIN LinkLookup ll 
        ON l.LookupID = ll.LinkedTo 
        AND ll.Class = 'udfsubgroup'
    JOIN CustomFields cf 
        ON cf.GroupID = l.LookupID 
        AND cf.SubGroupID = ll.LinkLookupID
    JOIN CustomFieldForms ff 
        ON ff.formID = cf.FormName
    LEFT JOIN 
    (
        SELECT CustomFieldID, MAX(PublicID) as PublicID
        FROM EntityDocument
        GROUP BY CustomFieldID
    ) dfed 
        ON cf.CustomFieldID = dfed.CustomFieldID
    WHERE 
        l.Class = 'udgroups'
        AND cf.InActive = 0
        AND ff.formName = @FormName
        AND (@DivisionUserLevelID IS NULL OR cf.UserLevelID = @DivisionUserLevelID OR cf.UserLevelID IS NULL)
        AND (@IsDetailsTab = 1 OR ((@FormID = 13 AND cf.TempID = @TempID) OR ISNULL(@FormID,0) <> 13))
        AND ((@IsDetailsTab = 1 AND ISNULL(cf.IsDisplayInDetails,0) = 1)
             OR (@IsDetailsTab = 0 AND ISNULL(cf.IsDisplayInDetails,0) = 0))
        AND (@IsDetailsTab = 1 OR
            ((@EnableWebForms = 1 AND ISNULL(l.OrAlternative,0) = 1)
            OR (@EnableWebForms = 0 AND ISNULL(l.OrAlternative,0) = 0)))
) ss

LEFT JOIN CustomFieldTable cfv 
    ON ss.CustomFieldID = cfv.CustomFieldID

-- ✅ Optimized Multiple Document Aggregation
LEFT JOIN
(
    SELECT 
        ed.CustomFieldValueID,
        STUFF(
            (
                SELECT ',' + 
                       CAST(ed2.EntityDocumentID AS VARCHAR(36)) + '~' + 
                       CAST(ed2.PublicID AS VARCHAR(36))
                FROM EntityDocument ed2
                WHERE ed2.CustomFieldValueID = ed.CustomFieldValueID
                FOR XML PATH(''), TYPE
            ).value('.', 'NVARCHAR(MAX)')
        ,1,1,'') AS DocumentInfo
    FROM EntityDocument ed
    GROUP BY ed.CustomFieldValueID
) edAgg
    ON cfv.CustomFieldValueID = edAgg.CustomFieldValueID

LEFT JOIN Users cd ON cfv.CreatedBy = cd.UserID
LEFT JOIN Users md ON cfv.ModifiedBy = md.UserID
LEFT JOIN Users vd ON cfv.VerifiedBy = vd.UserID

WHERE 
(
    @IsDetailsTab = 1 
    OR (@EnableWebForms = 1 AND @IsCustomize = 0 AND cfv.CustomFieldValueID IS NOT NULL)
    OR (@EnableWebForms = 1 AND @IsCustomize = 1)
    OR (@EnableWebForms = 0 AND @IsCustomize = 1)
    OR (@EnableWebForms = 0 AND @IsCustomize = 0)
)
AND (@GroupID IS NULL OR ss.GroupID = @GroupID)
AND (@SubGroupID IS NULL OR ss.SubGroupID = @SubGroupID)
AND ((SELECT COUNT(*) FROM @GroupIDs) = 0 
     OR ss.GroupID NOT IN (SELECT GroupID FROM @GroupIDs))

END
GO