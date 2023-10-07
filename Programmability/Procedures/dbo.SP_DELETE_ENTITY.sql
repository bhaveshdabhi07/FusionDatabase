SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_DELETE_ENTITY]
(@EntityID int)
AS

-- Delete Quote Details
IF OBJECT_ID(N'tempdb..#QuoteDocIDs', 'U') IS NOT NULL BEGIN DROP TABLE #QuoteDocIDs END
CREATE TABLE #QuoteDocIDs
(
ID int Identity(1,1),
DocID bigint
)
insert into #QuoteDocIDs(DocID)
select DocID from COST_ESTIMATE_MASTER where EntityID = @EntityID

delete from COST_ESTIMATE_DETAIL where DocID in (select DocID from #QuoteDocIDs)
delete from COST_ESTIMATE_MASTER where EntityID = @EntityID

-- Delete Invoice Details
IF OBJECT_ID(N'tempdb..#DebtorDocIDs', 'U') IS NOT NULL BEGIN DROP TABLE #DebtorDocIDs END
CREATE TABLE #DebtorDocIDs
(
ID int Identity(1,1),
DocID bigint
)
insert into #DebtorDocIDs(DocID)
select DocID from DEBTOR_MASTER where EntityID = @EntityID

delete from DEBTOR_DETAIL where DocID in (select DocID from #DebtorDocIDs)
delete from DEBTOR_PAYMENT where PaymentDocID in (select DocID from #DebtorDocIDs)
delete from DEBTOR_MASTER where EntityID = @EntityID


-- Delete Creditor Details
IF OBJECT_ID(N'tempdb..#CreditorDocIDs', 'U') IS NOT NULL BEGIN DROP TABLE #CreditorDocIDs END
CREATE TABLE #CreditorDocIDs
(
ID int Identity(1,1),
DocID bigint
)
insert into #CreditorDocIDs(DocID)
select DocID from CREDITOR_MASTER where EntityID = @EntityID

delete from CREDITOR_DETAIL where DocID in (select DocID from #CreditorDocIDs)
delete from CREDITOR_PAYMENT where PaymentDocID in (select DocID from #CreditorDocIDs)
delete from CREDITOR_MASTER where EntityID = @EntityID


-- Delete Project Details
IF OBJECT_ID(N'tempdb..#ProjectIDs', 'U') IS NOT NULL BEGIN DROP TABLE #ProjectIDs END
CREATE TABLE #ProjectIDs
(
ID int Identity(1,1),
ProjectID int
)
insert into #ProjectIDs(ProjectID)
select ProjectID from Projects where EntityID = @EntityID

delete from EXPENDITURE_MASTER where ProjectID in (select ProjectID from #ProjectIDs)
delete from AccStockControl where ProjectID in (select ProjectID from #ProjectIDs)
delete from Job_Stock where ProjectID in (select ProjectID from #ProjectIDs)

IF OBJECT_ID(N'tempdb..#ManufDocIDs', 'U') IS NOT NULL BEGIN DROP TABLE #ManufDocIDs END
CREATE TABLE #ManufDocIDs
(
ID int Identity(1,1),
DocID bigint
)
insert into #ManufDocIDs(DocID)
select DocID from AccMANUFACTURE where ProjectID in (select ProjectID from #ProjectIDs)

delete from AccMANUFACTURE_QC where DocID in (select DocID from #ManufDocIDs)

IF OBJECT_ID(N'tempdb..#LineIDs', 'U') IS NOT NULL BEGIN DROP TABLE #LineIDs END
CREATE TABLE #LineIDs
(
ID int Identity(1,1),
LineID bigint
)
insert into #LineIDs(LineID)
select LineID from AccMANUFACTURE_MATERIALS where DocID IN (select DocID from #ManufDocIDs)

delete from AccMANUFACTURE_PROCESS where MaterialLineID in (select LineID from #LineIDs)
delete from AccMANUFACTURE_MATERIALS where DocID IN (select DocID from #ManufDocIDs)
delete from AccMANUFACTURE where ProjectID in (select ProjectID from #ProjectIDs)

delete from COST_ESTIMATE_DETAIL where ProjectID in (select ProjectID from #ProjectIDs)

-- Delete Invoice Details
IF OBJECT_ID(N'tempdb..#DebDocIDs', 'U') IS NOT NULL BEGIN DROP TABLE #DebDocIDs END
CREATE TABLE #DebDocIDs
(
ID int Identity(1,1),
DocID bigint
)
insert into #DebDocIDs(DocID)
select DocID from DEBTOR_MASTER where ProjectID in (select ProjectID from #ProjectIDs)

delete from DEBTOR_DETAIL where DocID in (select DocID from #DebDocIDs)
delete from DEBTOR_PAYMENT where PaymentDocID in (select DocID from #DebDocIDs)
delete from DEBTOR_MASTER where ProjectID in (select ProjectID from #ProjectIDs)


-- Delete Creditor Details
IF OBJECT_ID(N'tempdb..#CredDocIDs', 'U') IS NOT NULL BEGIN DROP TABLE #CredDocIDs END
CREATE TABLE #CredDocIDs
(
ID int Identity(1,1),
DocID bigint
)
insert into #CredDocIDs(DocID)
select DocID from CREDITOR_MASTER where ProjectID in (select ProjectID from #ProjectIDs)

delete from CREDITOR_DETAIL where DocID in (select DocID from #CredDocIDs)
delete from CREDITOR_PAYMENT where PaymentDocID in (select DocID from #CredDocIDs)
delete from CREDITOR_MASTER where ProjectID in (select ProjectID from #ProjectIDs)

delete from Projects where EntityID = @EntityID

delete from LeadDetails where EntityID = @EntityID

delete from Tickets where EntityID = @EntityID

delete from Activity where EntityID = @EntityID

delete from Appointment where EntityID = @EntityID

delete from CallLog where EntityContactID IN (select EntityContactID from EntityContact where EntityID = @EntityID)

delete from EXPENDITURE_MASTER where ClientID = @EntityID

delete from CREDITOR_DETAIL where ClientID = @EntityID

IF OBJECT_ID(N'tempdb..#EntityDicIDs', 'U') IS NOT NULL BEGIN DROP TABLE #EntityDicIDs END
CREATE TABLE #EntityDicIDs
(
ID int Identity(1,1),
EntityDiscountID int
)
insert into #EntityDicIDs(EntityDiscountID)
select EntityDiscountID from accEntityDiscount where EntityID = @EntityID

delete from AccEntityDiscountStock where EntityDiscountID in (select EntityDiscountID from #EntityDicIDs)
delete from AccEntityDiscountStockSubType where EntityDiscountID in (select EntityDiscountID from #EntityDicIDs)
delete from AccEntityDiscountPriceCategory where EntityDiscountID in (select EntityDiscountID from #EntityDicIDs)
delete from AccEntityDiscountStockType where EntityDiscountID in (select EntityDiscountID from #EntityDicIDs)
delete from accEntityDiscount where EntityID = @EntityID

delete from Entity where EntityID = @EntityID


GO