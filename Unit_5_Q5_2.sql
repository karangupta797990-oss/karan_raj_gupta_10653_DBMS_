-- Name            : Karan Raj Gupta
-- Roll Number     : RU-25-10653
-- Unit Number     : 5
-- Question Number : 5.2
-- Practical Title : Automated Audit Trail Using Triggers
-- Run as a superuser (for example postgres), because the script creates roles.

DROP SCHEMA IF EXISTS q5_2 CASCADE;
DROP ROLE IF EXISTS q52_admin, q52_inventory_manager, q52_auditor;
CREATE SCHEMA q5_2;
SET search_path TO q5_2;

CREATE TABLE product (
    product_id INT PRIMARY KEY,
    name       VARCHAR(60) NOT NULL,
    price      NUMERIC(10,2) NOT NULL CHECK (price > 0),
    stock      INT NOT NULL CHECK (stock >= 0)
);
CREATE TABLE product_audit (
    audit_id   SERIAL PRIMARY KEY,
    product_id INT NOT NULL,
    operation  VARCHAR(6) NOT NULL,
    old_price  NUMERIC(10,2),
    new_price  NUMERIC(10,2),
    old_stock  INT,
    new_stock  INT,
    changed_at TIMESTAMP NOT NULL DEFAULT clock_timestamp(),
    changed_by TEXT NOT NULL
);

-- SECURITY DEFINER lets the trigger write the audit row although users cannot.
-- session_user records the login user (current_user would be the function owner).
-- After SET ROLE, the 'role' setting holds the acting role.
CREATE FUNCTION audit_product() RETURNS TRIGGER
LANGUAGE plpgsql SECURITY DEFINER SET search_path = q5_2, pg_temp AS $$
DECLARE
    v_user TEXT := COALESCE(NULLIF(current_setting('role'), 'none'), session_user);
BEGIN
    IF TG_OP = 'UPDATE' THEN
        INSERT INTO product_audit (product_id, operation, old_price, new_price, old_stock, new_stock, changed_by)
        VALUES (OLD.product_id, TG_OP, OLD.price, NEW.price, OLD.stock, NEW.stock, v_user);
        RETURN NEW;
    ELSE
        INSERT INTO product_audit (product_id, operation, old_price, old_stock, changed_by)
        VALUES (OLD.product_id, TG_OP, OLD.price, OLD.stock, v_user);
        RETURN OLD;
    END IF;
END $$;

CREATE TRIGGER trg_product_update
AFTER UPDATE OF price, stock ON product
FOR EACH ROW
WHEN (OLD.price IS DISTINCT FROM NEW.price OR OLD.stock IS DISTINCT FROM NEW.stock)
EXECUTE FUNCTION audit_product();

CREATE TRIGGER trg_product_delete
AFTER DELETE ON product
FOR EACH ROW EXECUTE FUNCTION audit_product();

INSERT INTO product VALUES (1,'Keyboard',900,50), (2,'Mouse',500,80), (3,'Webcam',2200,15);

-- Least-privilege roles
CREATE ROLE q52_admin NOLOGIN;
CREATE ROLE q52_inventory_manager NOLOGIN;
CREATE ROLE q52_auditor NOLOGIN;

GRANT USAGE ON SCHEMA q5_2 TO q52_admin, q52_inventory_manager, q52_auditor;
GRANT SELECT, INSERT, UPDATE, DELETE ON product TO q52_admin;
GRANT SELECT ON product_audit TO q52_admin;
GRANT SELECT, UPDATE (price, stock) ON product TO q52_inventory_manager;
GRANT SELECT ON product, product_audit TO q52_auditor;

\echo '--- Inventory manager: permitted update ---'
SET ROLE q52_inventory_manager;
UPDATE product SET price = 950, stock = 45 WHERE product_id = 1;
\echo '--- EXPECTED ERROR: manager cannot delete ---'
DELETE FROM product WHERE product_id = 2;
\echo '--- EXPECTED ERROR: manager cannot read the audit table ---'
SELECT * FROM product_audit;
RESET ROLE;

\echo '--- Administrator: permitted delete ---'
SET ROLE q52_admin;
DELETE FROM product WHERE product_id = 3;
\echo '--- EXPECTED ERROR: even the admin role cannot alter audit history ---'
DELETE FROM product_audit;
RESET ROLE;

\echo '--- Auditor: permitted read ---'
SET ROLE q52_auditor;
SELECT audit_id, product_id, operation, old_price, new_price, old_stock, new_stock, changed_by
FROM product_audit ORDER BY audit_id;
\echo '--- EXPECTED ERROR: auditor cannot update ---'
UPDATE product SET stock = 0 WHERE product_id = 1;
RESET ROLE;

\echo '--- Timestamps recorded ---'
SELECT audit_id, changed_at, changed_by FROM product_audit ORDER BY audit_id;
