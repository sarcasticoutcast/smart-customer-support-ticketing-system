# Smart Customer Support Ticketing System

A production-grade customer support ticketing system built on Salesforce by Mohammad Abdul Ghazni Hannan.

## Project Overview
This system automates customer support operations using Salesforce Service Cloud, Apex, Flows, LWC, and Experience Cloud.

## Features
- Automatic ticket categorization using keyword matching (Before Save Flow)
- Skill-based agent assignment using Apex trigger
- SLA policy enforcement with response and resolution deadlines
- Real-time SLA breach detection using Scheduled Apex
- Ticket history logging on every status change
- LWC Agent Dashboard showing open cases with SLA status badges
- Experience Cloud customer portal for ticket submission

## Technology Stack
- Salesforce Service Cloud
- Apex Classes and Triggers
- Record-Triggered Flows
- Scheduled Apex and Queueable Apex
- Lightning Web Components (LWC)
- Experience Cloud (Customer Portal)
- Reports and Dashboards

## Custom Objects
- SLA_Policy__c - Stores SLA response and resolution hours by priority
- Agent_Profile__c - Stores agent skills and capacity
- Ticket_History__c - Logs all case status changes

## Apex Classes
- AgentSelector.cls - Skill-based agent routing logic
- CaseTriggerHandler.cls - Handles before/after insert and after update
- CaseTrigger.trigger - Single trigger delegating to handler
- SLAEnforcer.cls - Schedulable class that queues SLA checks
- SLAEnforcerAsync.cls - Queueable class that detects breaches
- TicketHistoryHandler.cls - Logs status changes to Ticket_History__c
- AgentCaseListController.cls - Apex controller for LWC dashboard

## Test Classes
- AgentSelectorTest.cls - 85%+ coverage with positive and negative tests
- SLAEnforcerTest.cls - Tests both Schedulable and Queueable paths
- TicketHistoryHandlerTest.cls - Tests history creation and status logging

## How It Works
1. Customer submits a case through Experience Cloud portal or Service Console
2. Auto Category Flow categorizes the case based on subject keywords
3. CaseTrigger fires and calls AgentSelector to assign the best available agent
4. SLA Assignment Flow calculates response and resolution deadlines
5. SLAEnforcer runs hourly to detect At Risk and Breached cases
6. Agent sees their open cases on the LWC Agent Dashboard
7. Every status change is logged to Ticket_History__c

## Author
Mohammad Abdul Ghazni Hannan
Final Year Major Project - Salesforce CRM
