SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE procedure [dbo].[SP_CREATE_ACTION]
@UserID INT,
@EntityID INT, 
@EntityContactID INT, 
@StockID INT = null, 
@DivID INT = null, 
@ActivityTypeID INT, 
@ActionSectionID INT, 
@ActivityOutcomeID INT,
@Type INT
AS
/***************************************************************************
Created by        :     Dylan Auton
Created date      :     2018/10/30
Last modified by  :     Bhavesh Dabhi
Last modified     :     2018/11/03

***************************************************************************/

--TEST VARS
--DECLARE @UserID INT
--DECLARE @EntityContactID INT 
--DECLARE @StockID INT
--DECLARE @DivID INT
--DECLARE @ActivityTypeID INT
--DECLARE @ActionSectionID INT
--DECLARE @ActivityOutcomeID INT

--SET @UserID = 1
--SET @EntityContactID = 1
--SET @StockID = 41
--SET @DivID = 1
--SET @ActivityTypeID = 1
--SET @ActionSectionID = 1
--SET @ActivityOutcomeID = 1


INSERT INTO Activity(AddedByID, DivID, DateAdded, EntityContactID, Comments, DateAction, DateNextAction, ActivityTypeID, EntityID, ActionSectionID, ActivityOutcomeID)
SELECT
      @UserID,
      @DivID,
      GETDATE(),
      EC.EntityContactID ,
      (CASE WHEN @Type = 1 THEN ('New Demo For : ' + ISNULL(S.StockCode,'') + ' - ' + ISNULL(S.StockDescription,'')) ELSE 'Credit increase request' END),
      GETDATE(),
      GETDATE(),
      @ActivityTypeID,
      E.EntityID,
      @ActionSectionID,
      @ActivityOutcomeID
FROM Entity E 
LEFT JOIN EntityContact EC
	  ON  EC.EntityContactID = @EntityContactID
LEFT JOIN AccStock S
      ON S.StockID = @StockID
WHERE E.EntityID = @EntityID
GO