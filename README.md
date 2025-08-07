# Smart Contract Public Bail Bond and Court Services

A comprehensive blockchain-based system for managing bail bonds, court appearances, and pretrial services using Clarity smart contracts on the Stacks blockchain.

## System Overview

This system consists of five interconnected smart contracts that manage different aspects of the bail bond and court services ecosystem:

### 1. Bail Bondsman Licensing Contract (`bondsman-licensing.clar`)
- Issues and manages permits for bail bond agents
- Tracks compliance with regulations and licensing requirements
- Handles license renewals and suspensions
- Maintains a registry of authorized bondsmen

### 2. Bail Forfeiture Management Contract (`bail-forfeiture.clar`)
- Manages collection of forfeited bail bonds
- Tracks defendants who fail to appear in court
- Handles forfeiture proceedings and collections
- Manages payment schedules and settlements

### 3. Court Appearance Monitoring Contract (`court-monitoring.clar`)
- Tracks defendant compliance with court appearance requirements
- Records court dates and attendance
- Manages notifications and reminders
- Handles appearance verification

### 4. Fugitive Recovery Coordination Contract (`fugitive-recovery.clar`)
- Manages bounty hunter activities and licensing
- Coordinates fugitive apprehension efforts
- Tracks recovery assignments and completions
- Handles bounty payments and rewards

### 5. Pretrial Services Coordination Contract (`pretrial-services.clar`)
- Manages alternatives to cash bail
- Handles electronic monitoring assignments
- Tracks compliance with pretrial conditions
- Manages check-in requirements and violations

## Key Features

- **Decentralized Management**: All records are stored on-chain for transparency
- **Automated Compliance**: Smart contracts enforce rules and regulations automatically
- **Immutable Records**: All transactions and events are permanently recorded
- **Multi-stakeholder Access**: Different roles for judges, bondsmen, defendants, and recovery agents
- **Real-time Tracking**: Live status updates for all participants

## Contract Interactions

The contracts work together to provide a complete bail bond ecosystem:

1. **Bondsman Licensing** validates that only licensed agents can post bail
2. **Court Monitoring** tracks appearance compliance and triggers forfeiture when needed
3. **Bail Forfeiture** manages the collection process for missed appearances
4. **Fugitive Recovery** coordinates apprehension efforts for flight risks
5. **Pretrial Services** provides alternatives and monitoring for eligible defendants

## Data Types

### Principal Types
- **Bondsman**: Licensed bail bond agent
- **Defendant**: Person requiring bail services
- **Court**: Judicial authority managing cases
- **Recovery Agent**: Licensed bounty hunter
- **Monitor**: Pretrial services officer

### Status Types
- **License Status**: active, suspended, revoked, expired
- **Bail Status**: posted, active, forfeited, exonerated
- **Appearance Status**: scheduled, completed, missed, excused
- **Recovery Status**: assigned, in-progress, completed, failed

## Security Features

- Role-based access control for different user types
- Multi-signature requirements for high-value transactions
- Time-locked operations for critical functions
- Audit trails for all administrative actions
- Emergency pause functionality for system maintenance

## Getting Started

1. Deploy contracts in the following order:
    - bondsman-licensing.clar
    - court-monitoring.clar
    - bail-forfeiture.clar
    - fugitive-recovery.clar
    - pretrial-services.clar

2. Initialize system parameters and admin roles
3. Register initial bondsmen and recovery agents
4. Configure court jurisdictions and monitoring parameters

## Testing

Run the test suite with:
\`\`\`bash
npm test
\`\`\`

Tests cover all contract functions, edge cases, and integration scenarios.
