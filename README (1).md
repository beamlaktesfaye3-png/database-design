# HangarLog

## Project Overview
Maintenance work tracked on paper or in scattered spreadsheets makes it hard to see which aircraft need work, who is assigned and what is finished. HangarLog is a backend for technicians, inspectors and supervisors to track that in one place. Its goal is a clear, reliable record of every maintenance task.

It is a learning project, not a certified maintenance record system.

## Planned Features
- Register aircraft and update their status
- Open work orders with a priority
- Assign one or more technicians to a work order
- Mark work orders in progress or completed
- List open work by aircraft or technician

## Database Design
### Tables
- `aircraft`: each aircraft and its current status
- `technicians`: people who do, inspect or supervise the work
- `work_orders`: one maintenance task on one aircraft
- `work_order_assignments`: which technicians are on which work order

### Relationships
- One aircraft has many work orders (one-to-many).
- Work orders and technicians are many-to-many, through `work_order_assignments`.

### Constraints
- Aircraft registrations and technician emails are unique.
- Status, priority and role accept only listed values.
- A completed work order must have `closed_at`, unfinished ones must not, and it cannot be earlier than `opened_at`.
- Aircraft with work orders and technicians with assignments cannot be deleted. Deleting a work order removes its assignments.
- `description` and `closed_at` are optional. All other fields are required or filled by default.

## How to Set Up the Database
1. Create an empty PostgreSQL database.
2. Open pgAdmin Query Tool or psql.
3. Run `db.sql` against that database.

## Verification
Tested on PostgreSQL 16. `db.sql` created all four tables without errors.

| Check | Result |
|---|---|
| Insert aircraft `ET-ABC`, Cessna 172 | Succeeded |
| Insert aircraft without a model | Rejected: not-null violation |
| Insert `ET-ABC` again | Rejected: unique violation |
| Work order for aircraft id 999 | Rejected: foreign key violation |
| Completed work order without `closed_at` | Rejected: check violation |

## Future Development
Express routes to manage aircraft, work orders and assignments, then input validation and user login.

## Author
Beamlak Tesfaye
