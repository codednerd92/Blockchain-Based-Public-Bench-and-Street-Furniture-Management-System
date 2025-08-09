# Blockchain-Based Public Bench and Street Furniture Management System

A comprehensive smart contract system for managing public street furniture including benches, trash cans, bus stops, and seasonal outdoor furniture using Stacks blockchain and Clarity smart contracts.

## System Overview

This system consists of five interconnected smart contracts that manage different aspects of public street furniture:

### 1. Street Furniture Installation Contract (`furniture-installation.clar`)
- Coordinates placement of benches, trash cans, and bus stops
- Manages installation requests and approvals
- Tracks furniture inventory and locations
- Handles installation scheduling and contractor assignments

### 2. Maintenance and Repair Scheduling Contract (`maintenance-scheduling.clar`)
- Manages upkeep of public seating, tables, and outdoor furniture
- Schedules routine maintenance and emergency repairs
- Tracks maintenance history and costs
- Manages maintenance contractor assignments

### 3. Vandalism and Damage Reporting Contract (`damage-reporting.clar`)
- Tracks damage to street furniture and coordinates repairs
- Allows public reporting of vandalism and damage
- Manages damage assessment and repair prioritization
- Tracks repair costs and insurance claims

### 4. Accessibility Compliance Contract (`accessibility-compliance.clar`)
- Ensures street furniture placement doesn't block sidewalks or accessibility routes
- Validates ADA compliance for all installations
- Manages accessibility audits and compliance reports
- Tracks accessibility violations and corrections

### 5. Seasonal Furniture Management Contract (`seasonal-management.clar`)
- Coordinates installation and removal of seasonal outdoor furniture
- Manages seasonal schedules and weather-based decisions
- Tracks seasonal inventory and storage
- Handles seasonal contractor coordination

## Key Features

- **Decentralized Management**: All furniture data stored on blockchain for transparency
- **Public Participation**: Citizens can report issues and request installations
- **Automated Scheduling**: Smart contract-based maintenance and seasonal scheduling
- **Compliance Tracking**: Automated accessibility and safety compliance monitoring
- **Cost Management**: Transparent tracking of installation, maintenance, and repair costs
- **Contractor Management**: Decentralized contractor assignment and payment system

## Data Structures

### Furniture Types
- Benches
- Trash Cans
- Bus Stops
- Picnic Tables
- Bike Racks
- Seasonal Decorations

### Status Types
- Planned
- Installed
- Maintenance Required
- Under Repair
- Damaged
- Removed
- Seasonal Storage

## Smart Contract Architecture

Each contract operates independently with its own data storage and functions:

- **No Cross-Contract Calls**: Each contract is self-contained
- **Standardized Data Types**: Consistent data structures across contracts
- **Role-Based Access**: Different permission levels for city officials, contractors, and citizens
- **Event Logging**: Comprehensive logging for all actions and state changes

## Installation and Setup

1. Install Clarinet CLI
2. Clone this repository
3. Run `clarinet check` to validate contracts
4. Run `npm test` to execute test suite
5. Deploy contracts using `clarinet deploy`

## Testing

The system includes comprehensive tests using Vitest:
- Unit tests for each contract function
- Integration tests for contract interactions
- Edge case and error condition testing
- Performance and gas optimization tests

## Usage Examples

### Installing New Furniture
```clarity
(contract-call? .furniture-installation request-installation 
  "bench" 
  {x: u100, y: u200} 
  "Central Park entrance")
