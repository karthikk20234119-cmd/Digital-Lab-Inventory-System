# System Diagrams

This document describes the various diagrams used in the Digital Lab Inventory System.

## System Architecture Diagram

**Location**: `docs/system_architecture.png` (to be generated)

**Description**: High-level overview showing:
- Client layer (Browser/PWA)
- Application layer (Frontend/Backend)
- Data layer (PostgreSQL)
- External services (Email, SMS)
- Cloud infrastructure

**Tools to Generate**:
- Draw.io
- Lucidchart
- Microsoft Visio
- Mermaid.js

## Flowchart

**Location**: `docs/flowchart.png` (to be generated)

**Description**: Process flow from:
1. Login → Dashboard
2. Asset Management (CRUD)
3. QR Scanning
4. Issue/Return Workflow
5. Maintenance Tracking
6. Report Generation

**Mermaid Code**:
```mermaid
flowchart TD
    A[Login] --> B{Dashboard}
    B --> C[Asset List]
    B --> D[Scan QR]
    B --> E[Issue/Return]
    B --> F[Reports]
    C --> G[Add Asset]
    C --> H[Edit Asset]
    C --> I[View Asset]
    D --> J[Fetch Asset]
    E --> K[Select Asset]
    E --> L[Select User]
    K --> M[Issue Asset]
    L --> M
    M --> N[Update Status]
    F --> O[Generate Report]
    O --> P[Export PDF/CSV/XLSX]
```

## ER Diagram

**Location**: `docs/er_diagram.png` (to be generated)

**Description**: Entity Relationship Diagram showing:
- All database tables
- Primary keys (PK)
- Foreign keys (FK)
- Relationships (one-to-many, many-to-one)
- Attributes

**Key Entities**:
1. **Users** - System users with roles
2. **Departments** - College departments
3. **Assets** - Inventory items
4. **AssetCategories** - Asset categorization
5. **Transactions** - Issue/Return records
6. **MaintenanceLogs** - Maintenance history
7. **Notifications** - User notifications
8. **AuditLogs** - System audit trail
9. **QRCodes** - QR code data
10. **ConsumablesStock** - Stock levels

**Relationships**:
- Users (Many) → Departments (One)
- Assets (Many) → Departments (One)
- Assets (Many) → AssetCategories (One)
- Transactions (Many) → Assets (One)
- Transactions (Many) → Users (One)
- MaintenanceLogs (Many) → Assets (One)
- Notifications (Many) → Users (One)
- AuditLogs (Many) → Users (One)
- QRCodes (One) → Assets (One)
- ConsumablesStock (One) → Assets (One)

**Tools to Generate**:
- dbdiagram.io
- MySQL Workbench
- pgAdmin
- Draw.io

## UML Use Case Diagram

**Location**: `docs/uml_usecase.png` (to be generated)

**Description**: Shows actors and their use cases:

**Actors**:
- Admin
- Department Head
- Lab Manager
- Technician
- Student
- Auditor

**Use Cases**:
- Manage Assets
- Manage Departments
- Manage Users
- Scan QR Code
- Issue Asset
- Return Asset
- View Reports
- Generate QR Code
- Run Audit
- Schedule Maintenance

**Tools to Generate**:
- PlantUML
- Draw.io
- Lucidchart
- Visual Paradigm

## UML Sequence Diagram

**Location**: `docs/uml_sequence.png` (to be generated)

**Description**: Sequence of interactions for:
- User Login → JWT Token
- Scan Asset → Fetch Asset Details
- Issue Asset → Create Transaction → Update Asset → Notify User
- Return Asset → Update Transaction → Update Asset → Notify User

**Example Sequence**:
```
User → Frontend → Backend → Database
 │       │         │          │
 │Login  │         │          │
 │──────>│         │          │
 │       │Validate │          │
 │       │────────>│          │
 │       │         │Query     │
 │       │         │─────────>│
 │       │         │<─────────│
 │       │Generate │          │
 │       │Token    │          │
 │       │<────────│          │
 │Token  │         │          │
 │<──────│         │          │
```

**Tools to Generate**:
- PlantUML
- Draw.io
- SequenceDiagram.org

## UML Activity Diagram

**Location**: `docs/uml_activity.png` (to be generated)

**Description**: Activity flow for:
- Scan QR → Identify Asset → Validate Role → Process Transaction → Update Logs → Notify User

**Example Activity**:
```
[Start] → [Scan QR Code] → [Decode QR Data]
  ↓
[Fetch Asset] → {Asset Found?}
  ↓ Yes          ↓ No
[Check Status]  [Show Error]
  ↓              ↓
{Available?}   [End]
  ↓ Yes          ↓ No
[Validate Role] [Show Error]
  ↓              ↓
{Authorized?}  [End]
  ↓ Yes          ↓ No
[Process Transaction] [Show Error]
  ↓              ↓
[Update Asset]  [End]
  ↓
[Create Notification]
  ↓
[Log Audit]
  ↓
[End]
```

**Tools to Generate**:
- PlantUML
- Draw.io
- Visual Paradigm

## How to Generate Diagrams

### Option 1: Using Draw.io (Recommended)

1. Visit https://app.diagrams.net/
2. Create new diagram
3. Use templates or build from scratch
4. Export as PNG/SVG

### Option 2: Using PlantUML

1. Install PlantUML: https://plantuml.com/
2. Write diagram code in `.puml` files
3. Generate images using PlantUML compiler

### Option 3: Using Mermaid.js

1. Use Mermaid live editor: https://mermaid.live/
2. Write diagram code
3. Export as PNG/SVG

### Option 4: Using Database Tools

For ER diagrams:
- pgAdmin (PostgreSQL)
- MySQL Workbench
- dbdiagram.io

## Diagram Generation Script

Create a script to generate diagrams programmatically:

```bash
# generate_diagrams.sh
#!/bin/bash

# Generate ER diagram from database schema
pg_dump -s lab_inventory_db | python generate_erd.py > er_diagram.svg

# Generate sequence diagrams using PlantUML
plantuml docs/sequence.puml

# Generate use case diagrams
plantuml docs/usecase.puml

# Generate activity diagrams
plantuml docs/activity.puml
```

## Notes

- All diagrams should be included in `docs/` directory
- Diagrams should be in PNG or SVG format
- High resolution (at least 1920x1080) for presentations
- Include legend/notes where necessary
- Keep diagrams up-to-date with code changes

