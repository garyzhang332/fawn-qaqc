DELIMITER $$
CREATE PROCEDURE `WxTransferID`()
BEGIN
DECLARE done INTEGER DEFAULT 0;
DECLARE Loc nchar(4);
DECLARE last_time date;


DECLARE curLocation
	Cursor for
    Select distinct LocID
    From testfawn.station
    where LocID >= 110
    order by LocID asc;
    
	DECLARE CONTINUE HANDLER
	FOR NOT FOUND SET done = 1;
    

SET last_time = date_format((SELECT date(MAX(Time_UTC)) from testfawn.wx_latest), '%Y-%m-%d');


INSERT INTO STORE_DIFF_DAYS (wx_time) VALUES (last_time);

Open curLocation;   

	getMRows: LOOP
		FETCH curLocation into Loc; 
		IF done = 1 THEN
				LEAVE getMRows;
		END IF;
			
		
		SET @locID:= Loc;
		select Loc;
		
		call WxTransferDays(last_time, @locID); 
        
	END LOOP getMRows;
close curLocation;

-- call wx_missing_check();
-- call wx_duplicate_check();
-- call Range_check();
-- call Step_check();
-- call Consistency_check();
END$$
DELIMITER ;
