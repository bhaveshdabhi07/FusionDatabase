SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[LeadHasActivity]
(
	@LEADID BIGINT,
	@IsDeal bit,
	@UserID INT,
	@IsAdmin BIT
)
RETURNS varchar(max)
AS
BEGIN
	DECLARE @OverDue bigint = 0
	DECLARE @Future bigint = 0
	DECLARE @ResultVar bit = 0
	DECLARE @Count bigint = 0
	DECLARE @DateNow DateTime = GETDATE()
	DECLARE @Color varchar(max)

	-- Note
	--SET @OverDue = (SELECT count(1) FROM Notes WHERE LEADID = @LEADID AND [Date] <= @DateNow)
	--SET @Future = (SELECT count(1) FROM Notes WHERE LEADID = @LEADID AND [Date] > @DateNow)
	
	-- Call Log
	Begin
		IF @OverDue = 0
			SET @OverDue = (
				SELECT count(1) 
				FROM CallLog A
				LEFT JOIN LeadDetails LD ON LD.LeadID = A.LeadID OR LD.LeadID = A.DealID
				WHERE ((A.LeadID = @LeadID OR A.DealID = @LeadID) AND (IsDeal = @IsDeal OR (@IsDeal = 0 AND isDeal is NULL)))
				AND ISNULL(A.isComplete,0) = 0 AND Apptdate <= @DateNow AND (@IsAdmin = 1 OR A.UserID = @UserID)
			)
	END
	Begin
		IF @Future = 0
			SET @Future = (
				SELECT count(1) 
				FROM CallLog A
				LEFT JOIN LeadDetails LD ON LD.LeadID = A.LeadID OR LD.LeadID = A.DealID
				WHERE ((A.LeadID = @LeadID OR A.DealID = @LeadID) AND (IsDeal = @IsDeal OR (@IsDeal = 0 AND isDeal is NULL)))
				AND ISNULL(A.isComplete,0) = 0 AND Apptdate > @DateNow AND (@IsAdmin = 1 OR A.UserID = @UserID)
			)
	END

	-- Appointment
	Begin
		IF @OverDue = 0
			SET @OverDue = (
				SELECT count(1) 
				FROM Appointment A
				LEFT JOIN LeadDetails LD ON LD.LeadID = A.LeadID OR LD.LeadID = A.DealID
				WHERE ((A.LeadID = @LeadID OR A.DealID = @LeadID) AND (IsDeal = @IsDeal OR (@IsDeal = 0 AND isDeal is NULL)))
				AND ISNULL(A.Held,0) = 0 AND [Date] <= @DateNow AND (@IsAdmin = 1 OR A.ForUserID = @UserID)
			)
	END
	Begin
		IF @Future = 0
			SET @Future = (
				SELECT count(1) 
				FROM Appointment A
				LEFT JOIN LeadDetails LD ON LD.LeadID = A.LeadID OR LD.LeadID = A.DealID
				WHERE ((A.LeadID = @LeadID OR A.DealID = @LeadID) AND (IsDeal = @IsDeal OR (@IsDeal = 0 AND isDeal is NULL)))
				AND ISNULL(A.Held,0) = 0 AND [Date] > @DateNow AND (@IsAdmin = 1 OR A.ForUserID = @UserID)
			)
	END

	-- Activity
	Begin
		IF @OverDue = 0
			SET @OverDue = (
				SELECT count(1) 
				FROM Activity A
				LEFT JOIN LeadDetails LD ON LD.LeadID = A.LeadID OR LD.LeadID = A.DealID
				WHERE ((A.LeadID = @LeadID OR  A.DealID = @LeadID) AND (IsDeal = @IsDeal OR (@IsDeal = 0 AND isDeal is NULL)))
				AND ISNULL(A.isComplete,0) = 0 AND [DateAction] <= @DateNow AND (@IsAdmin = 1 OR A.UserID = @UserID)
			)
	END
	Begin
		IF @Future = 0
			SET @Future = (
				SELECT count(1) 
				FROM Activity A
				LEFT JOIN LeadDetails LD ON LD.LeadID = A.LeadID OR LD.LeadID = A.DealID
				WHERE ((A.LeadID = @LeadID OR  A.DealID = @LeadID) AND (IsDeal = @IsDeal OR (@IsDeal = 0 AND isDeal is NULL)))
				AND ISNULL(A.isComplete,0) = 0 AND [DateAction] > @DateNow AND (@IsAdmin = 1 OR A.UserID = @UserID)
			)
	END

	Set @Color = 'Orange'
	IF @Future > 0 AND @OverDue > 0
		Begin
			Set @Color = 'Purple'
		END
	Else If @Future > 0
		Begin
			Set @Color = 'Green'
		END
	Else If @OverDue > 0
		Begin
			Set @Color = 'Red'
		END

	RETURN @Color
END
GO