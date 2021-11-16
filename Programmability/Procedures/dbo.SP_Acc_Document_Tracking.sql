SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
--cv_Acc_Document_Tracking
CREATE PROCEDURE [dbo].[SP_Acc_Document_Tracking]
(
	@DocID int,
	@Source varchar(2)
)
AS

--------------------------------------
--Created By	:	Freddy
--Created Date	:	15/11/2021
--------------------------------------

SET NoCount on

DECLARE @Table Table  
(
        DocID integer,
		DocType varchar(75),
        PreviousDocID integer,
        DocNo integer,
        CreateDate datetime,
        CompleteDate datetime,
        [Source] varchar(2),
        CEDocID integer,
        DocStatus varchar(100),
        ClientPO  varchar(100),
		ProjectID integer,
		TicketID bigint
)

DECLARE @Counter as integer
DECLARE @LastCount as integer
--DECLARE @DocID as integer
--DECLARE @Source as varchar(2)
 
--SET @DOCID =   42165
--SET @Source =  'DM'

--Populate temp table with original document of interest
Insert into @Table
SELECT DocID, DocType,PreviousDocID,DocNo,DateCreated,DateCompleted,@Source,CEDocID,DocStatus,ClientPO, ProjectID,null as [TicketID] FROM DEBTOR_MASTER
WHERE DocID = @DocID AND @Source ='DM' and DocType <> 'Payment Receipt'
UNION ALL
SELECT PaymentDocID, 'Payment Receipt',InvoiceDocID,DocNo,DateCreated,DateCompleted,@Source,CEDocID,DocStatus,ClientPO, DM.ProjectID,null as [TicketID] FROM DEBTOR_PAYMENT DP
LEFT JOIN (SELECT DocID, DocNo,DateCreated, DateCompleted, DocType, DocStatus, CEDocID, ClientPO, ProjectID FROM DEBTOR_MASTER) DM ON DP.PaymentDocID = Dm.DocID
WHERE PaymentDocID = @DocID AND @Source ='DM' and DocType = 'Payment Receipt'
UNION ALL
SELECT distinct CM.DocID, DocType,PreviousDocID,DocNo,DateCreated,DateCompleted,@Source,CEDocID,DocStatus,ClientPO,isnull(CD.ProjectID,CM.ProjectID ),null as [TicketID] FROM CREDITOR_MASTER CM 
LEFT JOIN (SELECT ProjectID, DocID FROM CREDITOR_DETAIL ) CD ON CM.DocID = CD.DocID 
WHERE CM.DocID = @DocID AND @Source ='CM' and DocType <> 'Supplier Payment'
UNION ALL
SELECT PaymentDocID, 'Suppleir Payment',InvoiceDocID,DocNo,DateCreated,DateCompleted,@Source,CEDocID,DocStatus,ClientPO, DM.ProjectID,null as [TicketID] FROM CREDITOR_PAYMENT DP
LEFT JOIN (SELECT DocID, DocNo,DateCreated, DateCompleted, DocType, DocStatus, CEDocID, ClientPO, ProjectID FROM CREDITOR_MASTER) DM ON DP.PaymentDocID = Dm.DocID
WHERE PaymentDocID = @DocID AND @Source ='CM' and DocType = 'Supplier Payment'
UNION ALL
SELECT DocID, 'Quote',PreviousDocID,Case when isnull(Revision,0) > 1 then PreviousDocID ELSE  DocID END,DateCreated,DateCompleted,@Source,DocID,DocStatus,ClientPO, PRojectID,null as [TicketID] FROM COST_ESTIMATE_MASTER
WHERE DocID = @DocID AND @Source ='CE'
UNION ALL
SELECT ProjectID, 'Job',P.CreatedFromProjectID,ProjectID,DateAdded,DateCompleted,@Source,CEDocID,L.Value,ClientPO, ProjectID,TicketID as [TicketID] FROM Projects P
LEFT JOIN Lookup L ON P.ProjectStateID = L.LookupID
WHERE ProjectID = @DocID AND @Source ='JB' AND isnull(P.isJob,0) = 1 
UNION ALL
SELECT ProjectID, 'Project',P.CreatedFromProjectID,ProjectID,DateAdded,DateCompleted,@Source,CEDocID,L.Value,ClientPO, Null as [ProjectID], TicketID  FROM Projects P
LEFT JOIN Lookup L ON P.ProjectStateID = L.LookupID
WHERE ProjectID = @DocID AND @Source ='PJ' AND isnull(P.isJob,0) = 0 
UNION ALL
SELECT TicketID, 'Ticket',CEDocID,TicketID,DateCaptured,DateCompleted,@Source,CEDocID,TLTS.Value,ClientPO, JobID as [ProjectID], null as [TicketID] FROM Tickets T
LEFT JOIN Lookup TLTS ON T.tStatus = TLTS.LookupID
WHERE TicketID = @DocID AND @Source ='TK'
UNION ALL
SELECT DocID, 'Manufacturing',RaisedByDocID,DocID,DateCreated,DateCompleted,@Source,-1,case when isnull(IsComplete,0) = 1 then 'Completed' else 'Open' END, ExtJobNo  as ClientPO, ProjectID, null as [TicketID]    FROM AccManufacture
WHERE DocID = @DocID AND @Source ='MF'
UNION ALL
SELECT DocID, DocType,PreviousDocID,DocNo,DateCreated,DateCompleted,@Source,PODocID,DocStatus,ClientPO, ProjectID, null as [TicketID]  FROM EXPENDITURE_MASTER
WHERE DocID = @DocID AND @Source ='EM' 


--Clear out projects as we only want to link to jobs
UPDATE @Table 
SET ProjectID = null 
FROM @Table T
LEFT JOIN (SELECT ProjectID, isJob FROM Projects) P
ON T.ProjectID = P.ProjectID 
WHERE isnull(P.IsJob,0) = 0

UPDATE @Table 
SET TicketID = null
WHERE TicketID = 0

SET @LastCount = -1
SET @Counter = 0

WHILE @Counter > @LastCount
--Repeat this loop until no new documents are being added
BEGIN
 
    Insert into @Table
    
	SELECT distinct  A.DocID, A.DocType,A.PreviousDocID,A.DocNo, A.DateCreated,A.DateCompleted, A.[Source],A.CEDocID,A.DocStatus,A.ClientPO , A.ProjectID, A.TicketID 
	FROM
	(
			--Get Debtor docs
			SELECT  A.DocID, A.DocType,A.PreviousDocID,A.DocNo, A.DateCreated,A.DateCompleted,'DM' as [Source],A.CEDocID,A.DocStatus,A.ClientPO, A.ProjectID , null as [TicketID]
			FROM DEBTOR_MASTER A
    
			UNION ALL
    
			--Get Debtor Allocated Payment docs
			SELECT  
			A.DocID as [DocID], A.DocType,C.InvoiceDocID as [PreviousDocID],A.DocNo, A.DateCreated,A.DateCompleted,'DM',A.CEDocID,A.DocStatus,A.ClientPO, A.ProjectID, null as [TicketID]
			FROM DEBTOR_PAYMENT C
			LEFT JOIN  (SELECT * FROM DEBTOR_MASTER ) A ON C.PaymentDocID = A.DocID
   	
			UNION ALL

			--Get Creditor docs
    
			SELECT A.DocID, A.DocType,A.PreviousDocID,A.DocNo, A.DateCreated,A.DateCompleted,'CM',A.CEDocID,A.DocStatus,A.ClientPO , isnull(CD.ProjectID,A.ProjectID ), null as [TicketID]
			FROM CREDITOR_MASTER A
			LEFT JOIN (SELECT distinct DocID, ProjectID FROM CREDITOR_DETAIL) CD
			ON A.DocID = CD.DocID 

    
			UNION ALL
    
			--Get CREDITOR Allocated Payment docs
			SELECT A.DocID as [DocID], A.DocType,C.InvoiceDocID as [PreviousDocID],A.DocNo, A.DateCreated,A.DateCompleted,'CM',A.CEDocID,A.DocStatus,A.ClientPO , A.ProjectID, null as [TicketID] 
			FROM CREDITOR_PAYMENT C
			LEFT JOIN  (SELECT * FROM CREDITOR_MASTER )A ON C.PaymentDocID = A.DocID
    
			UNION ALL

			--Get Cost Estimate docs
			SELECT Distinct A.DocID, Case isnull((SELECT SELECTED FROM CRMSetup where variable = 'UseSO'),0) when 1 then 'Quote' ELSE 'Cost Estimate' END,A.PreviousDocID,   Case when isnull(A.Revision,0) > 1 then A.PreviousDocID ELSE  A.DocID END,DateCreated,A.DateCompleted,'CE',A.DocID , A.DocStatus,A.ClientPO, A.ProjectID, null as [TicketID] 
			FROM COST_ESTIMATE_MASTER A
    
			UNION ALL

			--Get Jobs
			SELECT A.ProjectID, 'Job',A.TicketID,A.ProjectID, A.DateAdded,A.DateCompleted,'JB',A.CEDocID,L.Value,A.ClientPO, A.ProjectID, TicketID   
			FROM Projects A
			LEFT JOIN Lookup L ON A.ProjectStateID = L.LookupID

			UNION ALL

			--Get Tickets
			SELECT A.TicketID, 'Ticket',A.CEDocID,  A.TicketID,DateCaptured,A.DateCompleted,'TK',A.CEDocID , TLTS.Value ,A.ClientPO, A.JobID, A.ticketID 
			FROM Tickets A
			LEFT JOIN Lookup TLTS ON A.tStatus = TLTS.LookupID
    
			UNION ALL
    
			--Get Manufacturing Jobs
			SELECT A.DocID, 'Manufacturing', A.RaisedByDocID, A.DocID, A.DateCreated,A.DateCompleted,'MF',-1, case when isnull(IsComplete,0) = 1 then 'Completed' else 'Open' END, ExtJobNo as ClientPO, A.ProjectID, null as [TicketID] 
			FROM AccManufacture A
    
			UNION ALL

			--Get Expense docs linked to creditor docs
			SELECT 
			A.DocID, A.DocType,A.PreviousDocID,A.DocNo, A.DateCreated,A.DateCompleted,'EM',A.PODocID,A.DocStatus,A.ClientPO, A.ProjectID, null as [TicketID]  
			FROM EXPENDITURE_MASTER A
		) A
		LEFT JOIN (SELECT * FROM @Table ) B
			ON 
			(
				(A.DocID = isnull(B.PreviousDocID,0) AND A.[Source] = B.[Source])
				OR 
				(isnull(A.PreviousDocID,0) = B.DocID AND A.[Source] = B.[Source])
				OR 
				(isnull(A.CEDocID,0) = isnull(B.CEDocID,0) AND isnull(B.CEDocID,0) > 0) 
				OR 
				(isnull(A.ProjectID,0) = isnull(B.ProjectID,-1) AND B.DocID =  @DOCID /*Only want the first entires job, not all subsequent ones*/ )
				OR 
				(isnull(A.TicketID ,0) = isnull(B.TicketID,-1) )
			)
		LEFT JOIN (SELECT * FROM @Table ) C
			ON A.DocID = C.DocID AND A.Source = C.Source
		WHERE B.DocID is not null
		AND C.DocID is null
					
					
    SET @LastCount = @Counter
    SET @Counter = (SELECT Count(DocID) FROM @Table)
END



SELECT distinct DocID ,DocType, DocNo, DocStatus as [Status],ClientPO FROM @Table 




Set NoCount Off
GO