# **How a TAP Student Adapts to Building & Deploying Applications from Scratch with AI Assistance**

The most important transformation in TAP is not learning React, .NET, Java, Python, or SQL. It is learning **how to think like an engineer when given an unknown problem.**

A TAP student must gradually become comfortable with this situation:

> "I have been given a business problem. I don't know all the technologies required. I don't know the complete solution. But I can investigate, learn, design, build, test, use AI responsibly, and deliver a working application."

That is the employability mindset.

# **1. Start with a business problem—not a technology**

Suppose a student receives this problem:

> Build a Student Assessment Management System where mentors can create tests, students can attempt tests, and mentors can review results.

A traditional student might ask:

- Which framework should I use?
- Where is the tutorial?
- Can you give me the source code?
- Which YouTube video should I follow?

A TAP student should ask:

- Who are the users?
- What problems are they experiencing?
- What are the business requirements?
- What data do we need to store?
- What operations are required?
- What does success look like?
- What is the simplest version we can deliver in 72 hours?

This is where AI becomes a thinking partner.

# **2. Phase 1 — Learn how to investigate the problem**

### **Student + AI interaction**

**Student:**

> I need to build a Student Assessment Management System. I am a beginner. Help me understand the problem. Don't generate code yet.

**AI:**

Let's identify the actors:

- Mentor
- Student
- Administrator

Core workflows:

- Mentor creates assessments.
- Mentor adds questions.
- Student attempts an assessment.
- System evaluates answers.
- Mentor reviews results.

The student now studies the domain.

```
Assessment
    │
    ├── Questions
    │      ├── Question Text
    │      ├── Options
    │      └── Correct Answer
    │
    └── Student Attempt
           ├── Student
           ├── Answers
           ├── Score
           └── Status
```

### **Student's responsibility**

AI can suggest, but the student must explain:

- What is an assessment?
- What is a question?
- Why can an assessment contain multiple questions?
- Can multiple students attempt the same assessment?
- Can a student attempt the same test twice?
- How should scores be calculated?

**Mentor checkpoint:** The student explains the domain model in their own words.

# **3. Phase 2 — Learn only what is necessary**

The student discovers knowledge gaps.

For example:

| Knowledge gap               | Learning task                           |
| --------------------------- | --------------------------------------- |
| Object-oriented programming | Understand classes and objects          |
| REST API                    | Understand HTTP and JSON                |
| Database                    | Learn tables, keys and relationships    |
| Frontend                    | Learn forms, events and state           |
| Testing                     | Learn assertions and test cases         |
| Deployment                  | Learn environment variables and hosting |

AI acts as a personalized learning assistant.

Student:

> Explain REST API using the Assessment System as an example. Show me the request and response. Give me a small exercise to solve myself.

AI explains the concept, provides an example and assigns an exercise.

The student doesn't need to learn the entire framework before starting. They learn **just-in-time fundamentals**, while building the project.

```
Business Problem
       ↓
Identify Knowledge Gap
       ↓
Learn Concept
       ↓
Practice Small Example
       ↓
Apply Concept to Project
       ↓
Get Feedback
```

This creates a learning loop.

# **4. Phase 3 — Design before coding**

The student asks AI to act as a software architect.

**Prompt:**

> Act as my software architecture mentor. Help me design a Student Assessment application. Use a modular monolith architecture. Do not generate the entire implementation. Guide me through design decisions.

Possible architecture:

### **Student Assessment Application**

**React Frontend**

Student UI • Mentor UI

**ASP.NET Core Web API**

Controllers / Endpoints • Validation

**Business / Service Layer**

AssessmentService • EvaluationService

**Repository / Data Access**

EF Core / SQL

**MySQL Database**

The student learns:

- Why layers exist.
- What responsibilities belong to each layer.
- How frontend communicates with backend.
- Why a database is required.
- How API contracts are designed.

AI can generate architecture alternatives—but the student must select and justify one.

# **5. Phase 4 — Build from scratch using AI as a pair programmer**

Now the student begins implementation.

The most important rule:

> **Never ask AI to generate the entire project in one prompt. Build one vertical slice at a time.**

A vertical slice is a complete small feature that travels from UI to backend to database and back.

## **Sprint 1: Build an Assessment API**

### **Task 1 — Create the project**

Student:

> I need to create an ASP.NET Core Web API project. Explain the commands. I want to understand each file generated by the template.

AI helps:

```
dotnet new webapi -n AssessmentApi
cd AssessmentApi
dotnet run
```

Student learns:

- What is a project?
- What is a solution?
- What is a Web API?
- What is Kestrel?
- What is Swagger/OpenAPI?
- What happens when `dotnet run` executes?

Student runs the application and observes the output.

AI does not replace the student's terminal. The student executes commands, observes results and investigates errors.

## **Task 2 — Build the first API endpoint**

Requirement:

> Return a list of assessments in JSON format.

The student first attempts the implementation.

```
app.MapGet("/api/assessments", () =>
{
    return new[]
    {
        new { Id = 1, Title = "C# Fundamentals" },
        new { Id = 2, Title = "SQL Fundamentals" }
    };
});
```

The student executes the endpoint.

```
GET /api/assessments
```

Expected response:

```
[
  {
    "id": 1,
    "title": "C# Fundamentals"
  },
  {
    "id": 2,
    "title": "SQL Fundamentals"
  }
]
```

### **Learning checkpoint**

The student should explain:

- What is HTTP GET?
- What is JSON?
- What is serialization?
- What is an endpoint?
- Why is the route `/api/assessments`?
- What happens between browser/Postman and the API?

The code is small. But the concepts behind it are important.

# **6. Phase 5 — AI-assisted implementation without dependency**

We should teach TAP students a disciplined AI collaboration pattern.

## **The AI Engineering Loop**

1. **Understand** — Read the requirement and clarify the problem.
2. **Attempt** — Write your own solution or pseudocode.
3. **Ask** — Ask AI for guidance, review or alternative solutions.
4. **Inspect** — Read and understand every generated line.
5. **Execute** — Run the code yourself.
6. **Test** — Validate behavior with expected and unexpected inputs.
7. **Debug** — Investigate failures, not just copy fixes.
8. **Explain** — Demonstrate your understanding to a mentor.

### **Four modes of AI assistance**

| Mode            | Student request                                                |
| --------------- | -------------------------------------------------------------- |
| Tutor           | "Explain dependency injection with an example."                |
| Pair programmer | "Help me implement this endpoint step by step."                |
| Reviewer        | "Review my code. Identify bugs without rewriting everything."  |
| Debugger        | "Analyze this error. Give me possible causes and experiments." |

The student should not make AI the default code generator.

They should first learn to use AI as a **mentor, reviewer, and debugging partner**.

# **7. Phase 6 — Implement the application feature by feature**

Instead of asking:

> Build me a complete assessment management system.

Break the problem into engineering tasks.

| Task | Feature           | Engineering concept  |
| ---- | ----------------- | -------------------- |
| 1    | List assessments  | HTTP GET             |
| 2    | Create assessment | HTTP POST            |
| 3    | Retrieve by ID    | Route parameters     |
| 4    | Update assessment | HTTP PUT             |
| 5    | Delete assessment | HTTP DELETE          |
| 6    | Store assessments | Database persistence |
| 7    | Add questions     | Relationships        |
| 8    | Conduct test      | Business workflow    |
| 9    | Evaluate answers  | Business logic       |
| 10   | Display result    | Frontend integration |

The student moves from one task to the next, building a working system.

### **Example feature workflow**

```
Requirement
    ↓
User Story
    ↓
Acceptance Criteria
    ↓
Design API Contract
    ↓
Implementation
    ↓
Unit Tests
    ↓
Integration Tests
    ↓
Demo
    ↓
Git Commit
```

Example user story:

> As a mentor, I want to create an assessment so that students can attempt it.

Acceptance criteria:

- Assessment must have a title.
- Title cannot be empty.
- Assessment must have a duration.
- Assessment should be saved in the database.
- API should return the created assessment ID.
- Invalid input should return a meaningful error.

AI can help create acceptance criteria and test cases, but the student validates whether they actually satisfy the business requirement.

# **8. Phase 7 — Connect frontend and backend**

Now the student learns full-stack integration.

```
                  Student
                    │
                    ▼
             React Application
                    │
             HTTP / JSON
                    │
                    ▼
            ASP.NET Core API
                    │
                    ▼
              Service Layer
                    │
                    ▼
              MySQL Database
```

Student's challenge:

> Display assessments retrieved from the backend API.

The AI mentor might explain:

- `fetch()`
- HTTP request
- `async/await`
- JSON parsing
- loading state
- error state
- React component state

But the student writes the component, executes it and connects it to their actual API.

A typical student should experience errors such as:

- CORS error
- Wrong API URL
- API not running
- JSON serialization issue
- Database connection error
- Port conflict
- Incorrect property names

These are not failures of the sprint.

**These are the actual engineering experiences the sprint is designed to produce.**

# **9. Phase 8 — Test and debug with AI**

AI can help the student investigate bugs systematically.

Suppose the application returns:

```
500 Internal Server Error
```

Weak approach:

> AI, fix my code.

Strong approach:

> Here is my endpoint, the exception, stack trace, database schema and request payload. Analyze the problem. Give me three possible causes. Suggest the smallest experiment to identify the root cause. Don't rewrite my entire application.

The student follows the debugging process:

```
Observe Error
    ↓
Reproduce Error
    ↓
Read Logs
    ↓
Form Hypothesis
    ↓
Test Hypothesis
    ↓
Find Root Cause
    ↓
Fix
    ↓
Regression Test
```

### **TAP debugging principle**

> AI may suggest a solution. The student must prove that the solution works.

# **10. Phase 9 — Deploy the application**

Many students stop when their application runs locally.

TAP students should continue until another person can access their application.

## **Deployment journey**

```
Developer Laptop
      │
      ▼
GitHub Repository
      │
      ▼
Build & Test
      │
      ▼
Deployment Pipeline
      │
      ▼
Hosting Environment
      │
      ├── Frontend
      ├── Backend API
      └── Database
      │
      ▼
Live Application
```

The student learns:

- Git and GitHub
- Environment variables
- Secrets management
- Production configuration
- Build and publish
- Hosting
- Database configuration
- Logs
- Health checks
- Deployment troubleshooting

AI can explain deployment instructions, help configure pipeline YAML, diagnose deployment logs and suggest troubleshooting experiments.

But the student must personally deploy, validate and demonstrate the running application.

# **11. The actual 72-hour TAP sprint**

Here is how I would organize a student's first application-building sprint.

## **Day 1 — Learn + Design + Start**

Goal: Understand the problem and establish a working foundation.

| 09:00–10:00 | Business problem and user stories            |
| ----------- | -------------------------------------------- |
| 10:00–12:00 | Learn fundamentals and technology concepts   |
| 13:00–14:00 | Architecture, data model and API design      |
| 14:00–17:00 | Environment setup and initial implementation |
| 17:00–18:00 | Mentor review and Git commit                 |

**Day 1 deliverable:** Architecture diagram, repository, running initial application, first API endpoint.

## **Day 2 — Apply + Integrate + Test**

Goal: Implement the core business workflow.

| 09:00–10:00 | Review previous day's learning                  |
| ----------- | ----------------------------------------------- |
| 10:00–13:00 | Backend implementation and database integration |
| 14:00–16:00 | Frontend implementation                         |
| 16:00–17:00 | Frontend/backend integration                    |
| 17:00–18:00 | Testing, debugging and code review              |

**Day 2 deliverable:** Working application, database persistence, core tests and Git history.

## **Day 3 — Validate + Deploy + Demonstrate**

Goal: Deliver a working product.

| 09:00–11:00 | Complete remaining features                   |
| ----------- | --------------------------------------------- |
| 11:00–13:00 | Testing, validation and defect fixing         |
| 14:00–16:00 | Deployment and environment configuration      |
| 16:00–17:00 | Live demo and mentor evaluation               |
| 17:00–18:00 | Retrospective and learning-gap identification |

**Day 3 deliverable:** Live URL, GitHub repository, tests, README, demo and retrospective.

The 72 hours represents a sprint window, not a requirement for continuous work without rest. Students should work in sustainable, scheduled sessions.

# **12. How mentors evaluate the student**

The mentor should not ask only:

> Did you complete the application?

Instead, evaluate the student's engineering capability.

| Assessment            | What the mentor observes                                                   |
| --------------------- | -------------------------------------------------------------------------- |
| Problem understanding | Can student explain business requirements?                                 |
| Fundamentals          | Can student explain HTTP, OOP, SQL, API and architecture?                  |
| AI usage              | Can student formulate effective prompts and critically evaluate AI output? |
| Implementation        | Can student independently modify and extend the code?                      |
| Debugging             | Can student diagnose and solve errors?                                     |
| Testing               | Can student validate positive and negative scenarios?                      |
| Deployment            | Can student deploy and troubleshoot?                                       |
| Communication         | Can student explain design and trade-offs?                                 |
| Ownership             | Does student understand every component they submit?                       |

### **Critical assessment: AI independence test**

At the end of each sprint, the mentor gives the student a small unseen modification.

For example:

> Add a search endpoint to filter assessments by title.

The student must complete the task without asking AI to generate the entire solution.

AI can be used as a reference, but the mentor observes how the student reasons.

This is how we distinguish:

- AI-dependent coder
- AI-assisted developer
- Independent engineer capable of leveraging AI

# **13. What happens after the first sprint?**

The student's first application is only the beginning.

Each sprint changes the challenge.

## **Increasing Engineering Independence**

1. **Sprint 1:** AI explains concepts; student follows guided implementation.
2. **Sprint 2:** Student designs; AI reviews and suggests improvements.
3. **Sprint 3:** Student implements; AI assists debugging.
4. **Sprint 4:** Student builds an unfamiliar feature with limited guidance.
5. **Sprint 5:** Student adapts an existing architecture or codebase.
6. **Sprint 6:** Student delivers an assigned work item with engineering team expectations.

The progression is deliberate:

**AI-led learning → AI-assisted building → AI-assisted engineering → independent engineering judgment.**

# **14. What evidence does the TAP student produce?**

By the end of the BUILD foundation, every student should have tangible evidence:

## **Student Engineering Evidence Portfolio**

- Business requirements / user stories
- Architecture diagram
- Database schema
- API specification
- GitHub repository
- Meaningful Git commits
- Working full-stack application
- Automated test suite
- Deployment pipeline
- Live deployment
- README and setup instructions
- AI interaction/reflection log
- Recorded technical demonstration
- Mentor assessment
- Sprint retrospective

## **The most important shift in TAP**

A conventional training approach says:

> First learn all technologies. Then build a project.

TAP should say:

> Start solving a real problem. Discover what you don't know. Learn the fundamentals. Use AI to accelerate understanding. Build incrementally. Test your assumptions. Deploy. Explain. Repeat.

That is how a student adapts to building applications from scratch—even when the technology stack, business domain, and project requirements are unfamiliar.

**The TAP principle:**

> We don't train students to memorize frameworks.
>
> We train them to enter an unfamiliar problem, understand it, learn the required technologies, leverage AI, build a solution, deploy it, and take ownership of the outcome.
>
> **The technology may change. The engineering mindset must remain.**

I can develop this into a **TAP Student AI Engineering Playbook**—a step-by-step handbook containing student prompts, mentor checkpoints, daily tasks, coding exercises, deployment guides, and the 72-hour sprint evaluation rubric.&#x20;
 