# Running ReliefNet

This is an academic database project developed by a three-person team at TED University (CMPE 232, Fall 2026; group Aftershock).

## Requirements

- Microsoft SQL Server 2025 Developer Edition
- SQL Server Management Studio (SSMS)

## Database setup

1. Connect to a local SQL Server development instance.
2. Open and execute `ReliefNet_Schema.sql` to create a new ReliefNet database, 16 tables, indexes, views, triggers, and stored procedures.
3. Open and execute `ReliefNet_SampleData_and_DML.sql` against the newly created empty database. It adds synthetic demonstration records and runs presentation queries.

The scripts are intended for a new local development database, not a production environment. Demo user records are disabled and have non-functional password placeholders.

See `ReliefNet_SSMS_Diagram_final.png` for the relational schema diagram.

## Privacy

Public demonstration data is synthetic. Real personal data, identifiers, phone numbers, actual shelter coordinates, and active credentials should not be committed.

