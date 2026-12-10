-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE SEQUENCE seq_ticket_id
  START WITH 700000000000000001
  INCREMENT BY 1
  MAXVALUE 999999999999999999
  NOCYCLE
  CACHE 20;

-- Check: the sequence starts above every loaded ticket
SELECT (SELECT MAX(ticket_id) FROM ticket) AS highest_loaded_ticket,
       700000000000000001                  AS first_new_ticket
  FROM dual;
