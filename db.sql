-- HangarLog: aircraft maintenance task tracker (PostgreSQL)
-- Tables are created parents first so every foreign key has a target.

CREATE TABLE aircraft (
    id           INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    registration VARCHAR(10) NOT NULL UNIQUE,
    model        VARCHAR(60) NOT NULL,
    status       VARCHAR(20) NOT NULL DEFAULT 'in_service'
                 CHECK (status IN ('in_service', 'in_maintenance', 'grounded')),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE technicians (
    id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(120) NOT NULL UNIQUE,
    role       VARCHAR(20) NOT NULL DEFAULT 'technician'
               CHECK (role IN ('technician', 'inspector', 'supervisor'))
);

CREATE TABLE work_orders (
    id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    -- RESTRICT keeps maintenance history: an aircraft with work orders cannot be deleted
    aircraft_id INTEGER NOT NULL REFERENCES aircraft(id) ON DELETE RESTRICT,
    title       VARCHAR(150) NOT NULL,
    description TEXT,  -- optional extra detail
    priority    VARCHAR(10) NOT NULL DEFAULT 'medium'
                CHECK (priority IN ('low', 'medium', 'high')),
    status      VARCHAR(20) NOT NULL DEFAULT 'open'
                CHECK (status IN ('open', 'in_progress', 'completed')),
    opened_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    closed_at   TIMESTAMPTZ,  -- NULL until the work is completed
    CHECK (closed_at >= opened_at),
    -- a completed order must have a closing time, and only a completed one may
    CHECK ((status = 'completed') = (closed_at IS NOT NULL))
);

-- Junction table: a technician works on many orders, an order can have many technicians
CREATE TABLE work_order_assignments (
    work_order_id INTEGER NOT NULL REFERENCES work_orders(id) ON DELETE CASCADE,
    technician_id INTEGER NOT NULL REFERENCES technicians(id) ON DELETE RESTRICT,
    assigned_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (work_order_id, technician_id)  -- no duplicate assignments
);
