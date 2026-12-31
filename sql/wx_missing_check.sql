DELIMITER $$
CREATE PROCEDURE `wx_missing_check`()
BEGIN
DECLARE done INTEGER DEFAULT 0;
DECLARE Loc nchar(4);
DECLARE last_time date;


DECLARE curLocation
	Cursor for
    SELECT distinct LocID
    From testfawn.station
    where LocID >= 110
    order by LocID asc;
    
	DECLARE CONTINUE HANDLER
	FOR NOT FOUND SET done = 1;
    

-- SET last_time = date_format((SELECT max(wx_time) FROM STORE_DIFF_DAYS LIMIT 1), '%Y-%m-%d') ;

Open curLocation;   

	getMRows: LOOP
		FETCH curLocation into Loc; 
		IF done = 1 THEN
				LEAVE getMRows;
		END IF;
			
		
		SET @locID:= Loc;
-- 		select Loc;
			
        
		call Missing_check_loop_day(last_time, @locID); 
        
	END LOOP getMRows;
close curLocation;
END$$
DELIMITER ;
