# **Transflower Sprint Execution Playbook**

**From Sprint Backlog to Working Product Increment**

TRANSFLOWER LEARNING · TAP · PRODUCT ENGINEERING · AGILE SCRUM

This playbook is designed as a practical learning and execution guide for Transflower TAP students working in Agile software development teams.

The objective is to help students understand how a professional Scrum Team receives a Sprint Backlog, organizes engineering activities, collaborates, develops software, validates quality and delivers a working Product Increment.

## **Playbook objectives**

- Understand the Scrum framework through practical execution.
- Convert user stories into engineering tasks.
- Organize individual and team responsibilities.
- Execute a two-week sprint.
- Practice Git, code reviews, testing and CI/CD.
- Track sprint progress and impediments.
- Demonstrate a working product increment.
- Learn continuous improvement through retrospectives.

# TRANSFLOWER SPRINT EXECUTION PLAYBOOK

## From Sprint Backlog to Working Product Increment

**Organization:** Transflower Learning\
**Program:** Transflower Acceleration Program (TAP)\
**Learning Area:** Agile Scrum and Product Engineering\
**Target Audience:** Software Engineering Students and Scrum Teams\
**Sprint Duration:** 2 Weeks (10 Working Days)\
**Project Reference:** Transflower Retail Store

---

# 1. Introduction

Software development is not simply about writing code. It is about converting business requirements into working software through collaboration, engineering discipline and continuous feedback.

In an Agile environment, a Scrum Team receives a Sprint Goal and creates a Sprint Backlog during Sprint Planning.

The team's responsibility is to execute that Sprint Backlog and produce a usable Product Increment.

A Sprint Backlog consists of:

1. Sprint Goal – Why are we executing this sprint?
2. Selected Product Backlog Items – What are we planning to deliver?
3. Actionable Plan – How will we accomplish the work?

**Important Principle:**

The Sprint Backlog is owned and continuously adapted by the Developers. It is not a fixed task allocation sheet handed down by a project manager.

# 2. Sprint Execution Lifecycle

The following lifecycle describes how the Scrum Team works.

```
             PRODUCT BACKLOG
                    |
                    v
              SPRINT PLANNING
                    |
                    v
               SPRINT GOAL
                    |
                    v
              SPRINT BACKLOG
                    |
                    v
             SPRINT EXECUTION
                    |
       +------------+------------+
       |            |            |
       v            v            v
     DESIGN       DEVELOP       TEST
       |            |            |
       +------------+------------+
                    |
                    v
              INTEGRATION
                    |
                    v
             PRODUCT INCREMENT
                    |
          +---------+---------+
          |                   |
          v                   v
      SPRINT REVIEW     RETROSPECTIVE
          |                   |
          v                   v
    PRODUCT FEEDBACK    IMPROVEMENT
          |                   |
          +---------+---------+
                    |
                    v
                NEXT SPRINT
```

# 3. Scrum Team Structure

A Scrum Team consists of three accountabilities.

## 3.1 Product Owner

Responsibilities:

- Define and communicate the Product Goal.
- Manage and order the Product Backlog.
- Clarify business requirements.
- Define acceptance expectations.
- Engage with stakeholders.
- Review the Product Increment and provide feedback.

## 3.2 Scrum Master

Responsibilities:

- Establish Scrum understanding.
- Facilitate Scrum events when needed.
- Help the team improve its effectiveness.
- Identify and help resolve impediments.
- Support collaboration between team members.
- Promote transparency and continuous improvement.

## 3.3 Developers

Developers are responsible for creating a usable Increment every Sprint.

Responsibilities:

- Create the Sprint Backlog.
- Break stories into engineering tasks.
- Design and implement functionality.
- Write and review code.
- Perform testing.
- Integrate components.
- Maintain quality standards.
- Adapt their execution plan.
- Achieve the Sprint Goal.

**Note:** QA, frontend, backend, database and DevOps specialists can all be Developers within the Scrum Team. These are technical specializations, not separate Scrum accountabilities.

# 4. Sprint Preparation Checklist

Before starting implementation, the Scrum Team should verify the following.

| No. | Action Point                    | Expected Outcome      |
| --- | ------------------------------- | --------------------- |
| 1   | Understand Sprint Goal          | Business clarity      |
| 2   | Review user stories             | Requirement clarity   |
| 3   | Examine acceptance criteria     | Testable expectations |
| 4   | Identify dependencies           | Dependency visibility |
| 5   | Discuss technical approach      | Design agreement      |
| 6   | Identify risks                  | Risk awareness        |
| 7   | Break stories into tasks        | Execution plan        |
| 8   | Estimate work                   | Capacity awareness    |
| 9   | Confirm Definition of Done      | Quality agreement     |
| 10  | Prepare development environment | Execution readiness   |

# 5. Reference Project – Transflower Retail Store

## Business Scenario

Transflower wants to develop an online retail application where customers can register, log in, browse products and purchase products.

The engineering team will build the application incrementally through multiple sprints.

## Proposed Technology Stack

| Layer                | Technology                    |
| -------------------- | ----------------------------- |
| Frontend             | React                         |
| Backend              | ASP.NET Core Web API          |
| Programming Language | C#                            |
| Database             | MySQL                         |
| Version Control      | Git and GitHub                |
| Testing              | xUnit and Playwright          |
| API Testing          | Postman                       |
| CI/CD                | GitHub Actions                |
| Deployment           | Docker-based test environment |

## Product Goal

Build a secure and user-friendly retail application that enables customers to discover products and complete purchases.

# 6. Sample Two-Week Sprint

## Sprint 1 – Customer Registration and Authentication

### Sprint Goal

Enable customers to register and securely authenticate themselves in the Transflower Retail Store.

### Selected User Stories

**US-01: Customer Registration**

As a new customer, I want to register myself so that I can access the retail application.

**US-02: Customer Login**

As a registered customer, I want to log in so that I can access my account.

**US-03: Registration Validation**

As a customer, I want the application to validate my registration information so that incorrect or duplicate information is rejected.

## 6.1 Acceptance Criteria

### US-01: Registration

- Customer can enter name, email and password.
- Mandatory fields are validated.
- Email format is validated.
- Duplicate email registration is rejected.
- Password is securely hashed before storage.
- Successful registration produces an appropriate response.

### US-02: Login

- Registered customers can log in.
- Invalid credentials are rejected.
- Authentication tokens are issued securely.
- Protected endpoints reject unauthenticated requests.
- Logout or token expiry is handled appropriately.

### US-03: Validation

- Empty mandatory fields are rejected.
- Invalid email formats are rejected.
- Password requirements are enforced.
- Duplicate registration is handled gracefully.
- Validation errors are meaningful.

# 7. Sprint Backlog – Engineering Task Breakdown

The following is an illustrative task breakdown.

| Task ID | Engineering Task                   | Estimated Effort |
| ------- | ---------------------------------- | ---------------- |
| T01     | Analyze registration requirements  | 2 hours          |
| T02     | Design database schema             | 2 hours          |
| T03     | Create Customer entity             | 2 hours          |
| T04     | Implement repository               | 3 hours          |
| T05     | Develop Registration API           | 4 hours          |
| T06     | Implement validation               | 3 hours          |
| T07     | Develop Registration UI            | 4 hours          |
| T08     | Integrate frontend and backend     | 3 hours          |
| T09     | Implement Login API                | 4 hours          |
| T10     | Implement authentication           | 4 hours          |
| T11     | Develop Login UI                   | 3 hours          |
| T12     | Write unit tests                   | 4 hours          |
| T13     | Develop automation tests           | 4 hours          |
| T14     | Integration and regression testing | 3 hours          |
| T15     | Code review and deployment         | 3 hours          |

Effort estimates are illustrative and should be refined by the team. They are not story points.

# 8. Daily Sprint Execution Plan

## Day 1 – Requirement Understanding and Sprint Setup

Activities:

- Understand Sprint Goal.
- Discuss selected user stories.
- Review acceptance criteria.
- Identify technical dependencies.
- Create Git repository.
- Configure development environment.
- Agree on Definition of Done.

Deliverables:

- Requirement understanding document.
- Sprint task breakdown.
- Git repository.
- Development environment.

## Day 2 – System Design and Database Design

Activities:

- Design application architecture.
- Design Customer database table.
- Identify API endpoints.
- Define request and response models.
- Discuss validation and security requirements.

Deliverables:

- Architecture diagram.
- Database schema.
- API contract.

## Day 3 – Backend Development

Activities:

- Create ASP.NET Core project.
- Implement Customer entity.
- Implement repository.
- Configure database connectivity.
- Develop registration endpoint.

Deliverables:

- Working backend project.
- Customer persistence functionality.
- Registration API.

## Day 4 – Frontend Development

Activities:

- Create React application.
- Design registration page.
- Implement form validation.
- Connect frontend to backend.
- Handle API responses.

Deliverables:

- Registration UI.
- Frontend and backend integration.

## Day 5 – Registration Integration and Testing

Activities:

- Complete registration workflow.
- Test valid registration.
- Test invalid registration.
- Test duplicate email.
- Perform unit testing.
- Conduct peer code review.

Deliverables:

- Working registration functionality.
- Unit test results.
- Code review feedback.

## Day 6 – Authentication Development

Activities:

- Implement login endpoint.
- Validate user credentials.
- Implement password verification.
- Generate authentication tokens.
- Configure authentication middleware.

Deliverables:

- Login API.
- Authentication functionality.

## Day 7 – Login UI and Authorization

Activities:

- Develop login page.
- Integrate login API.
- Implement authenticated navigation.
- Protect dashboard routes.
- Validate unauthorized access.

Deliverables:

- Working login interface.
- Protected dashboard.

## Day 8 – Automation Testing

Activities:

- Prepare Playwright test cases.
- Automate registration tests.
- Automate login tests.
- Test invalid credentials.
- Test direct dashboard access without authentication.
- Execute regression tests.

Deliverables:

- Automation test suite.
- Test execution report.

## Day 9 – Integration and Deployment

Activities:

- Integrate all components.
- Resolve defects.
- Perform end-to-end testing.
- Execute CI pipeline.
- Deploy to test environment.
- Validate deployed functionality.

Deliverables:

- Integrated application.
- Successful deployment.
- Test evidence.

## Day 10 – Sprint Review and Retrospective

Activities:

- Demonstrate working functionality.
- Validate acceptance criteria.
- Collect Product Owner feedback.
- Discuss incomplete work.
- Conduct Sprint Retrospective.
- Record improvement action items.

Deliverables:

- Demonstrable Product Increment.
- Sprint Review feedback.
- Retrospective action items.

**Important:** A two-week sprint does not require every activity to happen sequentially. Developers should integrate and test continuously throughout the Sprint.

# 9. Daily Scrum Checklist

The Daily Scrum is a 15-minute event for Developers.

Discuss progress toward the Sprint Goal and adapt the execution plan.

Each Developer should be prepared to discuss:

1. What progress have I made toward the Sprint Goal?
2. What will I do today?
3. Are there any impediments affecting our progress?

Example:

| Developer | Previous Progress     | Next Action          | Impediment          |
| --------- | --------------------- | -------------------- | ------------------- |
| Dev 1     | Customer entity       | Registration API     | Database issue      |
| Dev 2     | Registration UI       | API integration      | API contract        |
| Dev 3     | Test scenarios        | Automation scripts   | Test environment    |
| Dev 4     | Authentication design | Login implementation | Token configuration |

The Daily Scrum is not a reporting ceremony to the Scrum Master.

Developers should collaborate and coordinate after the event whenever required.

# 10. Sprint Task Management Board

Maintain a transparent task board.

| TO DO             | IN PROGRESS      | REVIEW          | TESTING   | DONE                 |
| ----------------- | ---------------- | --------------- | --------- | -------------------- |
| Prepare API tests | Registration API | Customer entity | Login API | DB schema            |
| CI configuration  | Login UI         | Registration UI | Dashboard | Requirement analysis |

Task status must reflect actual progress.

A task moves to Done only when it satisfies the team's agreed Definition of Done.

# 11. Engineering Practices During Sprint

## 11.1 Git Workflow

Recommended workflow:

```
main
 |
 +---- develop
         |
         +---- feature/customer-registration
         |
         +---- feature/customer-login
         |
         +---- feature/authentication
```

Activities:

- Create feature branches.
- Commit small, meaningful changes.
- Push changes regularly.
- Raise pull requests.
- Perform peer reviews.
- Resolve review comments.
- Merge only after required checks pass.

## 11.2 Code Review Checklist

- Is the code readable?
- Are naming conventions followed?
- Is business logic separated from presentation?
- Are exceptions handled appropriately?
- Are inputs validated?
- Are security requirements addressed?
- Are unit tests included?
- Are unnecessary code duplications avoided?

## 11.3 Testing Strategy

| Testing Type        | Purpose                                    |
| ------------------- | ------------------------------------------ |
| Unit Testing        | Validate individual methods and components |
| API Testing         | Validate backend endpoints                 |
| Integration Testing | Validate interactions between components   |
| UI Testing          | Validate user interface behavior           |
| End-to-End Testing  | Validate complete customer journeys        |
| Regression Testing  | Ensure existing functionality still works  |

# 12. Definition of Done (DoD)

The Scrum Team should agree on a Definition of Done.

A Product Backlog Item is considered Done when:

- Implementation is completed.
- Coding standards are followed.
- Code review is completed.
- Unit tests pass.
- Relevant integration tests pass.
- Acceptance criteria are satisfied.
- Security requirements are verified.
- Relevant automation tests pass.
- No unresolved critical defects remain.
- Documentation is updated where required.
- Functionality is integrated into the product.
- The Increment meets the team's Definition of Done.

A feature that has been coded but not tested is not Done.

Work that does not satisfy the Definition of Done cannot be presented as part of the Done Increment.

# 13. Sprint Review Checklist

The Sprint Review is an opportunity to inspect the outcome of the Sprint with stakeholders.

Checklist:

- Demonstrate customer registration.
- Demonstrate successful login.
- Demonstrate invalid login handling.
- Demonstrate duplicate email validation.
- Demonstrate protected dashboard access.
- Show relevant test results.
- Explain completed Product Backlog Items.
- Discuss unfinished work.
- Collect stakeholder feedback.
- Discuss potential Product Backlog adaptations.

The Sprint Review is a collaborative working session, not merely a presentation.

# 14. Sprint Retrospective Framework

The Retrospective focuses on improving the team's effectiveness and quality.

Use the following four questions:

| Question              | Example                                         |
| --------------------- | ----------------------------------------------- |
| What went well?       | Good collaboration between frontend and backend |
| What did not go well? | Late API contract changes                       |
| What did we learn?    | Integration should begin earlier                |
| What should improve?  | Agree on API contracts during design            |

Every Retrospective should result in actionable improvement ideas.

Example:

**Improvement Action:** Every API contract must be reviewed and agreed upon before dependent frontend development begins.

Assign an owner and inspect progress in the next Sprint.

# 15. Sprint Metrics and Tracking

Metrics should help the team understand its performance and improve its planning.

| Metric                  | What It Indicates                     |
| ----------------------- | ------------------------------------- |
| Sprint Goal Achievement | Whether the Sprint Goal was achieved  |
| Sprint Burndown         | Remaining estimated work over time    |
| Velocity                | Historical amount of work completed   |
| Defect Count            | Identified product defects            |
| Test Pass Rate          | Quality of tested functionality       |
| Carryover Work          | Work not completed during the Sprint  |
| Deployment Success      | Reliability of the deployment process |

Do not use velocity as an individual developer performance score.

Do not encourage teams to maximize story points at the expense of product quality.

# 16. Scrum Team Execution Responsibilities

| Activity        | Product Owner          | Scrum Master                | Developers           |
| --------------- | ---------------------- | --------------------------- | -------------------- |
| Product Goal    | Accountable            | Supports                    | Contribute           |
| Product Backlog | Accountable            | Supports                    | Contribute           |
| Sprint Planning | Participates           | Facilitates effectiveness   | Participate and plan |
| Sprint Backlog  | Consulted              | Supports                    | Own and adapt        |
| Daily Scrum     | Optional               | Ensures Scrum is understood | Conduct              |
| Development     | Clarifies needs        | Removes impediments         | Responsible          |
| Testing         | Clarifies expectations | Supports effectiveness      | Responsible          |
| Sprint Review   | Leads collaboration    | Ensures event effectiveness | Demonstrate          |
| Retrospective   | Participates           | Ensures event effectiveness | Participate          |

# 17. Student Sprint Execution Assessment

The mentor can evaluate students based on demonstrated engineering practices.

| Assessment Area             | Marks   |
| --------------------------- | ------- |
| Requirement Understanding   | 10      |
| Task Breakdown and Planning | 10      |
| Technical Design            | 10      |
| Coding and Implementation   | 20      |
| Git and Collaboration       | 10      |
| Testing and Quality         | 15      |
| Integration and Deployment  | 10      |
| Sprint Review Demonstration | 10      |
| Retrospective and Learning  | 5       |
| **Total**                   | **100** |

Assessment should consider individual contributions and team outcomes. A student should be able to explain their own work and demonstrate it.

# 18. Reusable Sprint Execution Template

Use this template for every new sprint.

## Sprint Information

- Project:
- Sprint Number:
- Sprint Start Date:
- Sprint End Date:
- Sprint Goal:
- Scrum Team:
- Product Owner:
- Scrum Master:

## Sprint Backlog

| Story ID | User Story | Priority | Estimate | Status |
| -------- | ---------- | -------- | -------- | ------ |
| US-01    | <br>       | <br>     | <br>     | <br>   |
| US-02    | <br>       | <br>     | <br>     | <br>   |
| US-03    | <br>       | <br>     | <br>     | <br>   |

## Task Breakdown

| Task ID | Description | Owner/Collaborators | Estimate | Status |
| ------- | ----------- | ------------------- | -------- | ------ |
| T01     | <br>        | <br>                | <br>     | <br>   |
| T02     | <br>        | <br>                | <br>     | <br>   |
| T03     | <br>        | <br>                | <br>     | <br>   |

## Daily Progress

| Day    | Completed Work | Next Work | Impediments |
| ------ | -------------- | --------- | ----------- |
| Day 1  | <br>           | <br>      | <br>        |
| Day 2  | <br>           | <br>      | <br>        |
| Day 3  | <br>           | <br>      | <br>        |
| Day 4  | <br>           | <br>      | <br>        |
| Day 5  | <br>           | <br>      | <br>        |
| Day 6  | <br>           | <br>      | <br>        |
| Day 7  | <br>           | <br>      | <br>        |
| Day 8  | <br>           | <br>      | <br>        |
| Day 9  | <br>           | <br>      | <br>        |
| Day 10 | <br>           | <br>      | <br>        |

## Sprint Review

- Completed Product Backlog Items:
- Demonstrated Functionality:
- Stakeholder Feedback:
- Unfinished Work:
- Product Backlog Changes:

## Sprint Retrospective

- What went well?
- What did not go well?
- What did we learn?
- What will we improve in the next Sprint?

---

# 19. Mentor's Message to Transflower Students

Dear Students,

When you enter a software development organization, you will not receive a textbook chapter and be asked to implement it.

You will receive business requirements, user stories, technical constraints and a Sprint Goal.

Your responsibility is to understand the problem, collaborate with your team, design a solution, write code, test it, integrate it and demonstrate working software.

Remember:

- Requirements without execution are only documentation.
- Code without testing is unfinished engineering.
- Testing without business understanding is incomplete validation.
- Individual contribution without collaboration cannot create a successful product.
- A completed sprint without a working increment is not the desired outcome.

At Transflower, we want you to experience the responsibilities of a software engineer, not simply practice programming exercises.

**Our engineering philosophy:**

Learn → Understand → Design → Develop → Test → Integrate → Deploy → Improve.

> Don't just complete tasks. Take ownership of the product outcome.

**AI can suggest code. AI can generate tests. AI can explain architecture. But engineering ownership, judgment, collaboration and accountability must remain with the Scrum Team.**

**Transflower Learning – Building Engineers Through Product Engineering.**

## **Practical sprint execution dashboard**

The following is a reusable checklist for a mentor to track whether the team is following the playbook.

**Mentor's Sprint Readiness Tracker**

```
+----------------------------------------------------------+
|             TRANSFLOWER SPRINT DASHBOARD                 |
+----------------------------------------------------------+
| Project: Retail Store        Sprint: Sprint 01           |
| Scrum Master: Mentor         Team: Squad Alpha           |
| Sprint Goal: Customer Registration & Authentication      |
+----------------------------------------------------------+
|                                                          |
|              SPRINT READINESS PROGRESS                   |
|                                                          |
|                 COMPLETED: 0 / 20                        |
|                                                          |
|  [----------------------------------------] 0%           |
|                                                          |
+----------------------------------------------------------+
|                                                          |
|  +--------------------+  +--------------------+          |
|  | 1. UNDERSTANDING   |  | 2. SPRINT PLANNING |          |
|  |                    |  |                    |          |
|  | [ ] Goal understood|  | [ ] Tasks identified          |
|  | [ ] Stories review |  | [ ] Effort estimated          |
|  | [ ] Criteria       |  | [ ] Capacity considered       |
|  | [ ] Dependencies   |  | [ ] DoD agreed                |
|  +--------------------+  +--------------------+          |
|                                                          |
|  +--------------------+  +--------------------+          |
|  | 3. ENGINEERING     |  | 4. QUALITY         |          |
|  |                    |  |                    |          |
|  | [ ] Design review  |  | [ ] Unit tests     |          |
|  | [ ] Git commits    |  | [ ] API tests      |          |
|  | [ ] Peer review    |  | [ ] Automation     |          |
|  | [ ] CI performed   |  | [ ] Criteria       |          |
|  +--------------------+  +--------------------+          |
|                                                          |
|  +----------------------------------------------------+  |
|  | 5. SPRINT CLOSURE                                  |  |
|  |                                                    |  |
|  | [ ] Increment demonstrated                         |  |
|  | [ ] Stakeholder feedback collected                 |  |
|  | [ ] Retrospective conducted                        |  |
|  | [ ] Improvement actions recorded                   |  |
|  +----------------------------------------------------+  |
|                                                          |
+----------------------------------------------------------+
|  MENTOR ACTIONS                                          |
|                                                          |
|  - Review team readiness                                 |
|  - Identify incomplete activities                        |
|  - Guide students                                        |
|  - Monitor improvement actions                           |
|                                                          |
|  [ RESET CHECKLIST ]                                     |
+----------------------------------------------------------+

```
## **Recommended learning progression for TAP**

After students complete this playbook, I recommend a practical progression:

1. **Sprint 1:** Customer Registration and Authentication.
2. **Sprint 2:** Product Catalogue and Search.
3. **Sprint 3:** Shopping Cart and Inventory Validation.
4. **Sprint 4:** Order Processing and Payment Integration (using a safe payment sandbox).
5. **Sprint 5:** AI-enabled Product Recommendations and Conversational Shopping Assistant.

This allows students to experience an evolving software product rather than five disconnected coding assignments.

**The ultimate assessment:** Ask each student to explain the business problem, demonstrate their contribution, defend their technical decisions and show the tests proving that their functionality works.