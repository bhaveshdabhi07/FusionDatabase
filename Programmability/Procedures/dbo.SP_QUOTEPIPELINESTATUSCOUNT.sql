SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_QUOTEPIPELINESTATUSCOUNT]
(
@start BIGINT = null,
@end BIGINT = null,
@Order Int = null,
@Column varchar(max) = null,
@UserID AS INT,
@RoleID AS INT,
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

--Created by         :      Mubin Saiyed
--Created date       :      2020/04/10
--Last modified by  :     Bhavesh Dabhi
--Last modified     :     2020/10/14
--Comments		  :		Added Timeline status and timeline date filters

Declare @StatusViewColumn Table
	(
	StatusID int,
	Color nvarchar(max),
	Position int,
	UseCustomColor bit
	)

	insert into @StatusViewColumn
	select StatusID,StatusColor,Position,UseCustomColor from StatusViewColumn
	where UserID=@UserID and ClassType='QuoteStatus' and isListStatus IS NULL AND ISNULL(isHidden,0) !=1
	 
	Declare @UserCount int=0
	set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
	if @UserCount = 0
	BEGIN
	insert into @StatusViewColumn
	select StatusID,StatusColor,Position,UseCustomColor from StatusViewColumn
	where RoleID=@RoleID and ClassType='QuoteStatus' and isListStatus IS NULL AND ISNULL(isHidden,0)!=1
	END

if(isnull(@isSalesForcast,0) = 0)
	Begin
	Select svc.LookupID StatusID,svc.Value Status,ISNULL(y.Count,0) Count,isnull(_Total,0) _Total,svc.Color as StatusColor,svc.UseCustomColor
			from (select l.LookupID,l.Value,sc.Position,sc.Color,sc.UseCustomColor from @StatusViewColumn sc join Lookup l on sc.StatusID = l.LookupID where l.Class='QuoteStatus') svc 
			left join 
			(SELECT X.StatusID,X.Status,COUNT(X.DocID) Count,SUM(isnull(X.TotalIncl,0)) _Total
			 FROM 
			(SELECT qtmaster.docid, 
	qtmaster.entityid, 
	qtmaster.quotetype, 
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
		   AND ((@StatusID IS NULL OR QStatus.LookupID = @StatusID))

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
			qtmaster.expectedOrder
			) X 
			WHERE X.StatusID !=0 
			Group By X.StatusID,X.Status) y
			on svc.LookupID= y.StatusID
			order by svc.Position
		END
		ELSE
		BEGIN
			Declare @FirstDate datetime=DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)
			Declare @LastDate datetime=EOMONTH(DATEADD(month,3,@FirstDate))
			Declare @MonthDetails Table
			(
				StatusID int,
				Status nvarchar(max),
				Year nvarchar(6)
			)
			Insert into @MonthDetails
			
			SELECT  isnull(DATEPART(mm,DATEADD(MONTH, x.number, @FirstDate)),0),isnull(FORMAT(DATEADD(MONTH, x.number, @FirstDate), 'MMMM'),'Set Close date!'),FORMAT(DATEADD(MONTH, x.number, @FirstDate), 'yyyy')
			FROM    master.dbo.spt_values x
			WHERE   x.type = 'P'        
			AND     x.number <= DATEDIFF(MONTH, @FirstDate, @LastDate)
		
			Insert into @MonthDetails
			select 0,'Set Close date!',null

			
		Select svc.StatusID,svc.Status,svc.Year,ISNULL(y.Count,0) Count,isnull(y.Total,0) _Total,svc.Status ExpectedCloseDateMonth
		from @MonthDetails svc 
		left join 
		(
		SELECT  isnull(DATEPART(mm,X.expectedOrder),0) StatusID,isnull(FORMAT(X.expectedOrder, 'MMMM'),'Set Close date!') Status,
		isnull(FORMAT(X.expectedOrder, 'MMMM'),'Set Close date!') ExpectedCloseDateMonth,FORMAT(X.expectedOrder, 'yyyy') Year,
		COUNT(X.DocID) Count,SUM(X.TotalIncl) Total,
		MIN(expectedOrder) expectedOrder
			 FROM 
			(
			SELECT qtmaster.docid, 
				qtmaster.entityid, 
				qtmaster.quotetype, 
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
					   AND ((((@StatusID IS NULL AND qtmaster.expectedOrder is NULL) OR (Cast(qtmaster.expectedOrder as date) > @FirstDate AND Cast(qtmaster.expectedOrder as date) <= @LastDate)))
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
						qtmaster.expectedOrder
						) X 
						Group By DATEPART(mm,X.expectedOrder),FORMAT(X.expectedOrder, 'MMMM'),FORMAT(X.expectedOrder, 'yyyy')
		) y
		on svc.StatusID= y.StatusID
		order by StatusID
		END
END
GO