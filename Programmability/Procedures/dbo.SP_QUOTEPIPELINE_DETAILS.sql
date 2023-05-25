SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_QUOTEPIPELINE_DETAILS]
(
@start BIGINT = null,
@end BIGINT = null,
@Order Int = null,
@Column varchar(max) = null,
@UserID AS INT,
@IsAdmin bit = null,
@ClientName AS VARCHAR(MAX),
@Descr AS VARCHAR(MAX),
@DocID AS VARCHAR(MAX),
@SalesRepIDs varchar(max) = null,
@DivisionIDs AS VARCHAR(MAX) = null,
@AssetIDs AS VARCHAR(MAX) = null,
@Status AS VARCHAR(MAX) = null,
@StatusID AS INT = null,
@SrchDateFrom as datetime = null,
@SrchDateTo as datetime = null,
@CFromDate as datetime = null,
@CToDate as datetime = null,
@ExpectedDateFrom as datetime = null,
@ExpectedDateTo as datetime = null,
@isSalesForcast bit = null,
@TimelineStatusList nvarchar(max) = null,
@TimelineDateFrom datetime = null,
@TimelineDateTo datetime = null
)
AS
BEGIN

--Created by         :      Bhavesh Dabhi
--Created date       :      2019/01/15
--Last modified by  :     Bhavesh Dabhi
--Last modified     :     2020/10/14
--Comments		  :		Added Timeline status and timeline date filters


DECLARE @UserModuleID int
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'Quote')

SELECT outtbl.* into #tmptbl
FROM (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @Order = 0 THEN ISNULL(X.StatusDate,X.docid) END desc,
CASE WHEN @Order = 1 AND @Column = 'company' THEN X.company END,
CASE WHEN @Order = 2 AND @Column = 'company' THEN X.company END desc,
CASE WHEN @Order = 1 AND @Column = 'name' THEN X.firstname END,
CASE WHEN @Order = 2 AND @Column = 'name' THEN X.firstname END desc,
CASE WHEN @Order = 1 AND @Column = 'datecreated' THEN X.datecreated END,
CASE WHEN @Order = 2 AND @Column = 'datecreated' THEN X.datecreated END desc,
CASE WHEN @Order = 1 AND @Column = 'contact' THEN X.ContactName END,
CASE WHEN @Order = 2 AND @Column = 'contact' THEN X.ContactName END desc,
CASE WHEN @Order = 1 AND @Column = 'description' THEN X.Descr END,
CASE WHEN @Order = 2 AND @Column = 'description' THEN X.Descr END desc,
CASE WHEN @Order = 1 AND @Column = 'value' THEN X.TotalIncl END,
CASE WHEN @Order = 2 AND @Column = 'value' THEN X.TotalIncl END desc
) AS [Key],*
FROM
(
SELECT qtmaster.docid, 
qtmaster.entityid, 
qtmaster.quotetype,
CASE WHEN qtmaster.QuoteType =1 THEN IIF(qtmaster.B2BDealerClientID is not null,'B2C Quote','B2B Order') WHEN qtmaster.QuoteType = 3 THEN 'Roller Blinds' WHEN qtmaster.QuoteType = 4 THEN 'Pricing Calculation' ELSE 'Standard Quote' END QuoteTypeName,    
ent.company, 
QStatus.lookupid AS StatusID, 
qtmaster.docstatus as Status, 
Isnull((SELECT TOP 1 firstname + ' ' + surname 
        FROM   entitycontact 
        WHERE  EntityContactID = qtmaster.attentionof), '') AS ContactName, 
qtmaster.datecompleted, 
qtmaster.datecreated, 
salrep.firstname, 
salrep.surname, 
stf.FirstName + ' ' + stf.Surname AS SalesRepname,
stf.StaffPicture as SalesRepImage,
qtmaster.descr, 
qtmaster.attentionof, 
Sum(qtitem.priceex * qtitem.qty * ( ( 
    ( 100 - ( qtitem.discperc ) ) / 100 ) * ( 
    qtitem.tax / 100 + 1 ) )) AS TotalIncl, 
ent.email AS CompanyEmail,
qtmaster.expectedOrder,
(select TOP 1 DateChanged from COST_ESTIMATE_STATUS_LOG where DocID = qtmaster.DocID order by DateChanged desc) as StatusDate
FROM   cost_estimate_master qtmaster 
       JOIN entity ent 
         ON qtmaster.entityid = ent.entityid 
       LEFT JOIN users salrep 
         ON qtmaster.salesrepid = salrep.userid 
		  LEFT JOIN Staff stf 
         ON salrep.StaffID = stf.StaffID 
       LEFT JOIN cost_estimate_detail qtitem 
              ON qtmaster.docid = qtitem.docid 
       LEFT JOIN (select * from Lookup where Class ='QuoteStatus') QStatus 
              ON qtmaster.docstatus = QStatus.value 
WHERE ( ent.company LIKE '%' + @ClientName + '%' 
              OR @ClientName IS NULL ) 
		AND (qtmaster.Descr LIKE '%' + @Descr + '%' 
              OR @Descr IS NULL ) 
		AND (Convert(varchar,qtmaster.DocID) LIKE '%' + @DocID + '%' 
				OR @DocID IS NULL ) 
	   AND (ISNULL(@IsAdmin, 0) = 1 OR (qtmaster.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserId)))
       AND (@SalesRepIDs IS NULL OR CharIndex(',' + convert(varchar, qtmaster.SalesRepID) +',' ,  ',' + @SalesRepIDs + ',') > 0)
	   AND (@AssetIDs IS NULL OR CharIndex(',' + convert(varchar, qtmaster.MasterAssetID) +',' ,  ',' + @AssetIDs + ',') > 0)
       AND ( qtmaster.DateCompleted >= @SrchDateFrom 
              OR @SrchDateFrom IS NULL ) 
       AND ( qtmaster.DateCompleted <= @SrchDateTo 
              OR @SrchDateTo IS NULL ) 
	   AND ( qtmaster.DateCreated >= @CFromDate 
              OR @CFromDate IS NULL ) 
       AND ( qtmaster.DateCreated <= @CToDate 
              OR @CToDate IS NULL ) 
       AND ( qtmaster.expectedOrder >= @ExpectedDateFrom 
              OR @ExpectedDateFrom IS NULL ) 
       AND ( qtmaster.expectedOrder <= @ExpectedDateTo
              OR @ExpectedDateTo IS NULL ) 
	   AND (@DivisionIDs IS NULL OR CharIndex(',' + convert(varchar, qtmaster.divisionid) +',' ,  ',' + @DivisionIDs + ',') > 0)
       AND ( Lower(qtmaster.docstatus) = Lower(@Status) 
              OR @Status IS NULL ) 
	   AND ((@isSalesForcast = 1 AND ((@StatusID IS NULL AND qtmaster.expectedOrder is NULL) OR (Month(qtmaster.expectedOrder) = @StatusID AND Year(qtmaster.expectedOrder) >= Year(GetDate()))))
	   OR (@isSalesForcast = 0 AND (@StatusID IS NULL OR QStatus.LookupID = @StatusID)))

	   AND ((@TimelineStatusList IS NULL AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL) OR
			(@TimelineStatusList IS NOT NULL AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL AND qtmaster.DocID IN (select lst.DocID from COST_ESTIMATE_STATUS_LOG lst where CHARINDEX(','+ convert(varchar,lst.NewDocStatus)+',',','+@TimelineStatusList+',')>0)) OR
			(@TimelineStatusList IS NULL AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND qtmaster.DocID IN (select lst.DocID from COST_ESTIMATE_STATUS_LOG lst where CAST(lst.DateChanged as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.DateChanged as DATE) <= CAST(@TimelineDateTo as DATE))) OR
			(@TimelineStatusList IS NOT NULL AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND qtmaster.DocID IN (select lst.DocID from COST_ESTIMATE_STATUS_LOG lst where  CAST(lst.DateChanged as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.DateChanged as DATE) <= CAST(@TimelineDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.NewDocStatus)+',',','+@TimelineStatusList+',')>0))
			)
GROUP  BY qtmaster.docid, 
		qtmaster.entityid, 
		ent.company, 
		qtmaster.docstatus, 
		qtmaster.datecompleted, 
		qtmaster.datecreated, 
		salrep.firstname, 
		salrep.surname, 
		stf.Firstname,
		stf.Surname,
		stf.StaffPicture,
		qtmaster.descr, 
		QStatus.lookupid, 
		qtmaster.roe, 
		qtmaster.revision, 
		qtmaster.createdby, 
		qtmaster.currency, 
		qtmaster.salesrepid, 
		qtmaster.divisionid, 
		qtmaster.quotetype, 
		qtmaster.attentionof, 
		qtmaster.tax, 
		qtmaster.clientpo, 
		ent.email,
		qtmaster.expectedOrder,
		qtmaster.B2BDealerClientID
)X
) outtbl

SELECT C.*,
(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID = C.DocID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@end + @Start) OR @end = -1)

If (OBJECT_ID('tempdb..#tmptbl') Is Not Null)
Begin
Drop Table #tmptbl
End
END
GO