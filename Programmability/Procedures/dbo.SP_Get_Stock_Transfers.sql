SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Get_Stock_Transfers] (    
@CurrentUserID INT,     
@CreatedByID INT,     
@Company VARCHAR(500),    
@ReceivedByID INT,     
@DocNum INT,     
@Status VARCHAR(100),     
@DateRequestedFrom DATETIME ,     
@DateRequestedTo DATETIME     
)    
AS    
    
-- exec SP_Get_Stock_Transfers 1,0,'',0,0,'open',null,null    
    
/***************************************************************************    
Created by   :     Johan Beukes    
Created date  :     2019/02/15    
Last modified by :     Hemendra
Last modified date  :     03/04/2025    
Note : Added StockID
***************************************************************************/    
    
--TEST Params    
--DECLARE @CurrentUserID INT    
--DECLARE @CreatedByID INT    
--DECLARE @Company VARCHAR(500)    
--DECLARE @ReceivedByID INT    
--DECLARE @DocNum INT    
--DECLARE @Status VARCHAR(100)    
--DECLARE @DateRequestedFrom DATETIME    
--DECLARE @DateRequestedTo DATETIME    
    
--SET @CurrentUserID = 1    
--SET @CreatedByID = 44    
--SET @Company = 'Test Comp'    
--SET @ReceivedByID = 50    
--SET @DocNum = 7    
--SET @Status = 'Open'    
--SET @DateRequestedFrom = '2018-02-07 00:00:00.000'    
--SET @DateRequestedTo  = '2200-12-07 00:00:00.000'    
    
 SELECT    
 ISNULL(left('00000000', 8- len(DM.DocNo)) + convert(varchar,DM.DocNo), Convert(varchar,DM.DocID)) as [DocumentNo],     
 DM.DocID,    
 E.Company as [ClientName],    
 convert(varchar,DM.DateCompleted,111) as [DocumentDate],    
 DM.DocStatus as [DocumentStatus] ,DM.StockCode,DM.SerialNumber,
 DM.StockDescription as Description,
ISNULL(DM.StockID,0) as [StockID]
 FROM EXPENDITURE_MASTER DM    
 LEFT JOIN (SELECT EntityID, AccountNum, Company FROM Entity) E     ON DM.ClientID = E.EntityID    
 LEFT JOIN (SELECT AssetID, SerialNo, StockID FROM AccAsset) A     ON DM.AssetID = A.AssetID    
 LEFT JOIN (SELECT StockID, StockDescription FROM AccStock) AStk     ON A.StockID = AStk.StockID    
 LEFT JOIN (SELECT userID, StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [Created By] FROM Users) UC     ON DM.CreatedBy = UC.UserID    
 LEFT JOIN (SELECT userID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [Authorised By] FROM Users) UA     ON DM.ProcessedBy = UA.UserID    
 LEFT JOIN (SELECT LinkLookupID, Value,LocationID,LinkedTo FROM LinkLookup) LCT     ON DM.ToContainerID = LCT.LinkLookupID     
 LEFT JOIN (SELECT LinkLookupID, Value,LocationID FROM LinkLookup) LCF     ON DM.FromContainerID = LCF.LinkLookupID    
 LEFT JOIN (SELECT StaffID, SupplierID, DepartmentID, JobDepartment, claimappr1, claimappr2, claimappr3, StaffNum FROM Staff) SS   ON SS.StaffID = UC.StaffID    
 LEFT JOIN (SELECT LookupID, Value FROM Lookup) LBU   ON LBU.LookupID = SS.JobDepartment    
 Left Join (SELECT GLCodeID, convert(varchar,GLCode) + ' - ' + isnull(L.Value,'') as [GLcode]  FROM AccGLCode GL LEFT JOIN Lookup L ON GL.GLCategoryID like L.LookupID ) Gl on GL.GLCodeID=DM.OverrideGLCodeID     
    
 WHERE      
 (E.Company like @Company or @Company = '')      
 AND  (DM.DocNo = ISNULL(@DocNum,0) OR @DocNum = 0)      
 AND  (DM.Processedby = ISNULL(@ReceivedByID,0) OR @ReceivedByID = 0)      
 AND  (DM.createdby = ISNULL(@CreatedByID,0) OR @CreatedByID = 0)      
 AND  (DM.DocStatus like  @Status or  @Status = '')      
 AND  (DM.DateCompleted is null or (@DateRequestedFrom is null and  @DateRequestedTo is null) or DM.DateCompleted between @DateRequestedFrom AND @DateRequestedTo )      
 AND  (DM.DivisionID in (SELECT DivisionID FROM UserDivisions WHERE UserID = @CurrentUserID ) OR LCT.LinkedTo in (SELECT DivisionID FROM UserDivisions WHERE UserID = @CurrentUserID ))      
 AND  (DM.DocType like 'Stock Transfer')      
 AND DM.DocStatus <> 'Completed'    
 ORDER BY DM.DocID Desc
GO