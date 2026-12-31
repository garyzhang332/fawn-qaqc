DELIMITER $$
CREATE PROCEDURE `wx_step_mean_std_loop_MID`(IN dist INT)
BEGIN
	-- declare all needed parameters in here
	DECLARE MID_done INTEGER DEFAULT 0;
	DECLARE MID INTEGER DEFAULT 1;
    -- DECLARE loc INTEGER DEFAULT 110;
	-- DECLARE ruleid  INTEGER DEFAULT 0;


            
	DECLARE MID_cur
		cursor FOR
			Select M_ID
			from testfawn.wx_measurement;
			

            
	DECLARE CONTINUE HANDLER FOR NOT FOUND SET MID_done = 1;
    
-- 	drop table if exists step_mean_std_test;
-- 	create table step_mean_std_test
-- 	(Loc_ID INT,
-- 	M_ID INT,
-- 	mean DECIMAL(10,6),
-- 	std DECIMAL(10,6)
-- 	);
--     
-- 	drop table if exists debug;
-- 	create table debug
-- 	(Loc_ID INT,
-- 	M_ID INT);
	
	
    
    OPEN MID_cur;
		-- select 'checkpoint';
		loopMID: LOOP
			FETCH MID_cur INTO MID;
			IF MID_done = 1 THEN  
				LEAVE loopMID;
			END IF;
           
            call wx_step_mean_std_loop_loc(dist, MID);
            
        END LOOP loopMID;
    CLOSE MID_cur;


END$$
DELIMITER ;
