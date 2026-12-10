-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C

-- A1. fk_ticket_trip: a trip that has tickets cannot be deleted.    Expect ORA-02292 ... FK_TICKET_TRIP - child record found
DELETE FROM trip WHERE trip_id = (SELECT MIN(trip_id) FROM trip);

-- A2. fk_bus_company: a company that owns buses cannot be deleted.   Expect ORA-02292 ... FK_BUS_COMPANY - child record found
DELETE FROM company WHERE company_name = 'RITCO LTD';

-- ============ B. ON DELETE CASCADE: children are deleted with the parent (fk_cashier_company) ============
INSERT INTO company (company_name) VALUES ('TEST COMPANY LTD');
INSERT INTO cashier (cashier_name, company_id) VALUES ('Cashier A. Test', (SELECT company_id FROM company WHERE company_name = 'TEST COMPANY LTD'));
INSERT INTO cashier (cashier_name, company_id) VALUES ('Cashier B. Test', (SELECT company_id FROM company WHERE company_name = 'TEST COMPANY LTD'));

-- BEFORE: 2 cashiers belong to the test company
SELECT ca.cashier_id, ca.cashier_name, co.company_name
  FROM cashier ca JOIN company co ON co.company_id = ca.company_id
 WHERE co.company_name = 'TEST COMPANY LTD';

DELETE FROM company WHERE company_name = 'TEST COMPANY LTD';

-- AFTER: 0 cashiers left, they were deleted automatically
SELECT COUNT(*) AS test_cashiers_left FROM cashier WHERE cashier_name LIKE '% Test';
ROLLBACK;

-- ============ C. ON DELETE SET NULL: the child stays, its FK becomes NULL (fk_ticket_cashier) ============
INSERT INTO cashier (cashier_name, company_id)
VALUES ('Cashier T. Test', (SELECT company_id FROM company WHERE company_name = 'RITCO LTD'));
INSERT INTO ticket (ticket_id, customer_name, trip_id, cashier_id)
VALUES (100000000000000003, 'SetNullTest', (SELECT MIN(trip_id) FROM trip),
        (SELECT cashier_id FROM cashier WHERE cashier_name = 'Cashier T. Test'));

-- BEFORE: the ticket has a cashier
SELECT ticket_id, customer_name, cashier_id FROM ticket WHERE ticket_id = 100000000000000003;

DELETE FROM cashier WHERE cashier_name = 'Cashier T. Test';

-- AFTER: the ticket is still there, cashier_id is NULL
SELECT ticket_id, customer_name, cashier_id FROM ticket WHERE ticket_id = 100000000000000003;
ROLLBACK;

-- Final check: real data untouched
SELECT COUNT(*) AS tickets FROM ticket;     -- 2993
SELECT COUNT(*) AS cashiers FROM cashier;   -- 12

-- ============ D. Protected view: DML through a WITH READ ONLY view is rejected ============
-- Expect ORA-42399: cannot perform a DML operation on a read-only view
UPDATE vw_route_fares SET fare_rwf = 1 WHERE ROWNUM = 1;
