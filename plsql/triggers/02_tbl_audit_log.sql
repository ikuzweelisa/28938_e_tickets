-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE TABLE audit_log (
  audit_id     NUMBER(12)     GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_audit_log_audit_id NOT NULL,
  db_user      VARCHAR2(128)  CONSTRAINT nn_audit_log_db_user NOT NULL,
  os_user      VARCHAR2(128),
  client_host  VARCHAR2(128),
  module       VARCHAR2(64),
  action_time  TIMESTAMP      DEFAULT SYSTIMESTAMP CONSTRAINT nn_audit_log_action_time NOT NULL,
  rule_date    DATE           CONSTRAINT nn_audit_log_rule_date NOT NULL,
  simulated    CHAR(1)        DEFAULT 'N' CONSTRAINT nn_audit_log_simulated NOT NULL,
  table_name   VARCHAR2(30)   CONSTRAINT nn_audit_log_table_name NOT NULL,
  operation    VARCHAR2(10)   CONSTRAINT nn_audit_log_operation NOT NULL,
  result       VARCHAR2(7)    CONSTRAINT nn_audit_log_result NOT NULL,
  reason       VARCHAR2(400),
  CONSTRAINT pk_audit_log PRIMARY KEY (audit_id) USING INDEX TABLESPACE busticket_idx,
  CONSTRAINT ck_audit_log_operation CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE', 'TEST_DATE')),
  CONSTRAINT ck_audit_log_result    CHECK (result IN ('ALLOWED', 'DENIED')),
  CONSTRAINT ck_audit_log_simulated CHECK (simulated IN ('Y', 'N'))
) TABLESPACE busticket_data;

-- rule_date  : the date the rule was checked against (differs from action_time
--              only when a test date was simulated, see pkg_bt_rule)
CREATE INDEX idx_audit_log_action_time ON audit_log (action_time)        TABLESPACE busticket_idx;
CREATE INDEX idx_audit_log_user_result ON audit_log (db_user, result)    TABLESPACE busticket_idx;
