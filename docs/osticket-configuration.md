# BrightPath Solutions — osTicket Configuration

## 1. Purpose

This document records the configuration of the simulated BrightPath Solutions
IT helpdesk using osTicket.

The objective was to build a structured service-desk environment that supports
incident intake, categorization, assignment, prioritization, SLA management
and communication with employees.

BrightPath Solutions is a fictional training environment. All employees,
accounts and incidents use fictional test data.

## 2. Lab Environment

| Component | Configuration |
|---|---|
| Helpdesk platform | osTicket v1.17.5 |
| Deployment | Docker Compose |
| Host environment | Kali Linux VM |
| Database | MariaDB |
| Email testing | Mailpit |
| Local access | http://192.168.150.128:8085 |
| Time zone | Africa/Kigali |

## 3. Organization, Staff, and User Directory

### Organization
The simulated company was registered as **BrightPath Solutions Ltd.** with
20 associated users linked to the organization profile.

![Organizations](../assets/screenshots/Screenshot%202026-12-28%20235601.png)

### User Directory
The user directory currently holds **23 simulated employee accounts** (Guest
status), including duplicate test entries for Liam Taylor and Noah Wilson
created on December 27, 2026.

![User Directory — Part 1](../assets/screenshots/Screenshot%202026-12-28%20235346.png)

![User Directory — Part 2](../assets/screenshots/Screenshot%202026-12-28%20235509.png)

### Support Agents
Four active agent accounts were configured across the support departments:

| Agent Name | Username | Status | Primary Department |
|---|---|---|---|
| Gilbert NSG | `itadmin` | Active | Service Desk (Administrator) |
| alex support | `alex.support` | Active | Service Desk |
| Daniel Support | `daniel.systems` | Active | Systems Support |
| Michael Network | `michael.network` | Active | Network Support |

The administrator profile (`itadmin`) was configured with Service Desk
department access and All Access permissions.

![Agents](../assets/screenshots/Screenshot%202026-12-28%20235646.png)

## 4. Department and Team Structure

The helpdesk separates ownership between **Departments** (public queues
mapped to the helpdesk email) and **Teams** (cross-departmental escalation
and specialist groups).

### Departments

| Department | Status | Type | Agents | Email Address |
|---|---|---|---|---|
| Service Desk *(Default)* | Active | Public | 2 | `helpdesk@brightpath.test` |
| Systems Support | Active | Public | 1 | `helpdesk@brightpath.test` |
| Network Support | Active | Public | 1 | `helpdesk@brightpath.test` |

![Departments](../assets/screenshots/Screenshot%202026-12-29%20000139.png)

### Teams

| Team Name | Status | Members |
|---|---|---:|
| Endpoint & Systems | Active | 2 |
| Helpdesk - Level 1 | Active | 2 |
| IT Escalation | Active | 3 |
| Network & Infrastructure | Active | 2 |

![Teams](../assets/screenshots/Screenshot%202026-12-29%20000056.png)

## 5. Help Topics and Custom Forms

Seven active, public Help Topics were configured and routed to the
appropriate departments with default priorities:

| Help Topic | Priority | Department | Custom Form / Notes |
|---|---|---|---|
| Access & Permissions | High | Systems Support | Access form (pending final employee-impact verification) |
| Feedback | Low | Service Desk | Feedback form — Tested |
| General Inquiry | Low | Service Desk | General Inquiry form — Tested |
| Hardware & Software Issues | Normal | Systems Support | Asset tag, device type, OS, affected component, error message & time |
| Network & Internet | High | Network Support | Network Support form (pending final structured-form verification) |
| Printing & Peripheral Issues | Normal | Service Desk | Printing form — Tested |
| Workstation Performance | Normal | Systems Support | Workstation form — Tested |

![Help Topics](../assets/screenshots/Screenshot%202026-12-28%20235711.png)

The custom forms were designed to collect structured information
before technicians begin troubleshooting.

**Verification note:** The Network & Internet topic initially required
additional structured-form validation. The Access & Permissions form
also had an unanswered employee-impact question during testing.
These items should only be marked complete after final verification.

### Form Attachment Verification
- **Access & Permissions (Verified):** Custom form **Access & Permissions Information** is attached, collecting `affected_system` (Required), `problem_start_time` (Optional), `username_work_account` (Required), `error_message` (Optional), and `other_employees_affected` (Required).

![Access and Permissions Custom Form](../assets/screenshots/Screenshot%202026-12-29%20001514.png)


- **Network & Internet (Verified):** Custom form **Network & Internet Information** is attached, collecting `connection_type` (Required), `affected_location` (Required), `ip_or_hostname` (Optional), `error_message` (Optional), and `other_employees_affected` (Required).

![Network and Internet Custom Form](../assets/screenshots/Screenshot%202026-12-29%20003502.png)

## 6. SLA and Priority Configuration

Four active SLA plans are configured (three custom targets plus the
system default):

| SLA Plan | Status | Grace Period (hrs) |
|---|---|---:|
| Default SLA *(Default)* | Active | 18 |
| Low - 24 Hour SLA | Active | 24 |
| Normal - 8 Hour SLA | Active | 8 |
| Urgent - 2 Hour SLA | Active | 2 |

![Service Level Agreements](../assets/screenshots/Screenshot%202026-12-28%20235738.png)

These targets support incident prioritization and service-desk workflow
practice. They do not imply that every ticket was resolved within its
target.

See [Ticketing and SLA Lab](ticketing-sla-lab.md) for further details.

## 7. Business Hours and Schedules

The simulated support schedule was configured under **Schedules** using:

- **Time zone:** Africa/Kigali
- **Business Hours:** `BrightPath Rwanda Business Hours` (Monday–Friday, 08:00–17:00)
- **Holiday Hours:** `Rwanda Public Holidays` (10 holiday entries)
- **Built-in schedules retained:** `24/5`, `24/7`, `U.S. Holidays`

![Schedules](../assets/screenshots/Screenshot%202026-12-28%20235825.png)

This schedule provides a consistent basis for service-desk operations
and SLA exercises.

## 8. Email Configuration

Three system email addresses were configured and routed to the **Service Desk**
department with Normal priority:

| Display Name | Email Address | Priority | Department |
|---|---|---|---|
| BrightPath IT Service Desk *(Default)* | `helpdesk@brightpath.test` | Normal | Service Desk |
| BrightPath IT Service Desk | `alerts@brightpath.test` | Normal | Service Desk |
| BrightPath IT Service Desk | `noreply@brightpath.test` | Normal | Service Desk |

![Email Addresses](../assets/screenshots/Screenshot%202026-12-29%20000027.png)

Mailpit was used as the local email-testing service, allowing email
workflow testing without relying on a real company mailbox.

No real employee credentials or email passwords should be committed
to this repository.

## 9. Roles (Staff Access Levels)
Four active access roles were configured under **Admin Panel → Agents → Roles**:

| Role Name | Status | Created On | Last Updated |
|---|---|---|---|
| All Access | Active | 2026-12-14 | 2026-12-14 18:07 |
| Expanded Access | Active | 2026-12-14 | 2026-12-19 19:08 |
| Limited Access | Active | 2026-12-14 | 2026-12-19 19:04 |
| View only | Active | 2026-12-14 | 2026-12-14 18:07 |

![Roles](../assets/screenshots/Screenshot%202026-12-29%20000111.png)

## 10. Configuration Verification

The following areas were exercised during setup:

- [x] Helpdesk deployment and administrator access
- [x] Organization (`BrightPath Solutions Ltd.`) and user directory creation
- [x] Support agent accounts (`itadmin`, `alex.support`, `daniel.systems`, `michael.network`)
- [x] Department and team-based ticket assignment
- [x] General Inquiry and Feedback topics
- [x] Hardware & Software Issues custom form
- [x] Printing & Peripheral Issues custom form
- [x] Workstation Performance custom form
- [x] Final Network & Internet form verification
- [x] Final Access & Permissions form verification
- [x] Business-hours and Rwanda public-holiday schedules
- [x] Local email-testing configuration (`helpdesk@`, `alerts@`, `noreply@`)
- [x] SLA workflow setup

Checkboxes should be updated only after the corresponding configuration
has been verified.

## 11. Security and Lab Limitations

- This is a locally hosted training environment.
- Employee identities and incident data are fictional.
- No production company systems were administered.
- Passwords, API keys and other secrets must not be stored in Git.
- Configuration changes should be tested before being treated as complete.

## 12. Learning Outcomes

This configuration exercise provided practical experience with:

- Helpdesk platform administration.
- Department, team, and agent access organization.
- Organization and employee account management.
- Incident categorization and priority routing.
- Custom ticket forms.
- SLA and business-hours configuration.
- Local email testing.
- Service-desk workflow design.