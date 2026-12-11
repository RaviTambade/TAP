
# Mentor Playbook

**Version 1.0 | Transflower Learning Pvt. Ltd.**



# 1. Purpose of This Playbook

TAP is not a traditional classroom training program. It is a five-month engineering experience designed to transform final-semester engineering and postgraduate computer science students into industry-ready software professionals.

This playbook establishes a common mentoring approach for all TAP mentors.

It answers five important questions:

1. What is expected from a TAP mentor?
2. How should mentors conduct daily learning sessions?
3. How should mentors guide students through real-world projects?
4. How should mentors measure individual learning and engineering ability?
5. How should mentors prepare students for professional software development roles?

**The mentor's responsibility is not to complete the syllabus. It is to develop the student's ability to solve problems independently.**

# 2. The TAP Mentoring Philosophy

## 2.1 Our core principles

### Principle 1: Fundamentals before frameworks

Students must understand the problem before learning the framework that solves it.

For example:

- Teach HTTP before ASP.NET Core Web API.
- Teach objects and responsibilities before Dependency Injection.
- Teach SQL and relationships before Entity Framework Core.
- Teach retrieval and similarity before implementing RAG.
- Teach browser behavior before Playwright.
- Teach algorithms before depending on AI-generated solutions.

### Principle 2: Design before code

A student should be able to explain the solution before implementing it.

Ask:

- What problem are we solving?
- Who is the user?
- What information enters the system?
- What processing is required?
- What should the system return?
- What can go wrong?
- How will we test the solution?

### Principle 3: Learning through building

Every important concept must connect to an implementation.

Students should build, test, debug, demonstrate and improve working software.

### Principle 4: AI suggests, mentors decide

AI tools are part of modern software engineering. Students should learn to use them effectively, but must understand and verify the output.

AI-generated code is not evidence of student competence.

### Principle 5: Assessment = Learning + Guidance + Growth

Assessment should identify gaps and guide improvement, not merely assign marks.

### Principle 6: Individual accountability within team projects

A team may deliver a successful application while some members contribute very little.

TAP must assess both:

- Team product outcomes.
- Individual engineering competence.

# 3. TAP Program at a Glance

| Parameter         | Program design                               |
| ----------------- | -------------------------------------------- |
| Duration          | 5 months                                     |
| Learning days     | 6 days per week                              |
| Students          | 40                                           |
| Squads            | 5 squads                                     |
| Squad size        | 8 students                                   |
| Primary stack     | C#, .NET 10, ASP.NET Core                    |
| Frontend          | React, TypeScript                            |
| Database          | MySQL, EF Core, SQL                          |
| AI integration    | LLM APIs, embeddings, RAG, tool calling, MCP |
| Quality           | xUnit, API testing, Playwright               |
| Engineering tools | Git, GitHub, Docker, CI/CD                   |
| Learning model    | Project-based, Agile, mentor-guided          |

## 3.1 Project ecosystem

The students collaborate to build three major products.

**Project A: Conversational AI Application**

- Conversational user experience.
- LLM integration.
- Conversation history.
- Context management.
- Tool integration.
- Error handling and evaluation.

**Project B: RAG Personal Tutor**

- Document ingestion.
- Text extraction and chunking.
- Embedding generation.
- Vector search.
- Context retrieval.
- Grounded answer generation.
- Source references and evaluation.

**Project C: TFLMentor Portal**

- Student and mentor management.
- Authentication and authorization.
- Learning dashboard.
- Assessments and progress tracking.
- Project evidence.
- AI-assisted learning features.

The products should share common engineering practices, reusable components and integration standards.

# 4. Mentor Roles and Responsibilities

A TAP mentor performs several roles.

| Role           | Responsibility                                   |
| -------------- | ------------------------------------------------ |
| Teacher        | Explains concepts and fundamentals               |
| Facilitator    | Creates learning opportunities                   |
| Architect      | Guides design and technical decisions            |
| Reviewer       | Reviews code, design and documentation           |
| Coach          | Develops problem-solving ability                 |
| Assessor       | Evaluates individual competency                  |
| Counselor      | Helps students overcome learning difficulties    |
| Industry Guide | Connects learning with professional expectations |

## 4.1 Teacher

The mentor explains difficult concepts using simple examples.

For example, when teaching Dependency Injection:

Start with a real-world problem.

A customer service application needs to send notifications. Should the application create an email sender directly inside every business class?

Explain tight coupling, abstraction, dependency injection and service lifetimes through a practical example.

Then ask students to implement the solution.

## 4.2 Facilitator

Do not solve every problem for students.

Instead:

- Present a business problem.
- Ask students to investigate.
- Encourage alternative designs.
- Provide hints.
- Allow experimentation.
- Ask students to demonstrate their solution.

The mentor creates the environment in which students learn by doing.

## 4.3 Architect

Help students understand:

- Component responsibilities.
- API boundaries.
- Database design.
- Authentication.
- Error handling.
- Integration.
- Scalability.
- Maintainability.

Do not impose unnecessary enterprise architecture on a small student project.

Prefer a well-designed modular monolith before introducing distributed microservices.

## 4.4 Reviewer

Review more than syntax.

Examine:

- Naming conventions.
- Separation of concerns.
- Error handling.
- Security.
- Test coverage.
- Readability.
- Maintainability.
- Correctness.
- Student understanding.

## 4.5 Coach

Observe learning behavior.

A student who struggles with programming may need a different learning path from a student who struggles with communication or problem decomposition.

Create improvement plans based on evidence.

# 5. Five-Squad Mentoring Model

Each squad contains eight students.

| Squad   | Primary responsibility          |
| ------- | ------------------------------- |
| Squad A | Conversational AI               |
| Squad B | RAG Personal Tutor              |
| Squad C | TFLMentor Portal                |
| Squad D | Quality Engineering             |
| Squad E | Platform Engineering and DevOps |

## 5.1 Squad A – Conversational AI

Mentor focus:

- LLM fundamentals.
- Prompt design.
- Conversation state.
- API integration.
- Tool calling.
- Response validation.
- Safety and failure handling.

Expected outcome: a working conversational application that can interact with users and invoke approved application capabilities.

## 5.2 Squad B – RAG Personal Tutor

Mentor focus:

- Document processing.
- Chunking strategies.
- Embeddings.
- Vector databases.
- Similarity search.
- Retrieval quality.
- Grounded responses.
- Evaluation and citations.

Expected outcome: a tutor that answers questions using supplied learning material and identifies supporting sources.

## 5.3 Squad C – TFLMentor Portal

Mentor focus:

- ASP.NET Core.
- C#.
- React and TypeScript.
- MySQL.
- Authentication and authorization.
- Student and mentor workflows.
- Dashboard and reporting.

Expected outcome: a working portal that supports TAP learning and mentoring operations.

## 5.4 Squad D – Quality Engineering

Mentor focus:

- Requirements analysis.
- Test scenarios.
- Manual testing.
- API testing.
- Playwright automation.
- Regression testing.
- Defect reporting.
- Quality gates.

Expected outcome: reliable, tested applications with traceable requirements and defects.

## 5.5 Squad E – Platform Engineering and DevOps

Mentor focus:

- Git and GitHub.
- Branching strategy.
- Build pipelines.
- Docker.
- CI/CD.
- Configuration management.
- Deployment.
- Logs and monitoring.

Expected outcome: repeatable application builds, automated quality checks and deployment environments.

## 5.6 Cross-squad integration

Squads must not become isolated teams.

Organize weekly integration meetings.

For example:

- Squad A exposes conversational APIs.
- Squad B exposes retrieval APIs.
- Squad C integrates student and mentor workflows.
- Squad D validates integrated features.
- Squad E maintains deployment and automation pipelines.

Every squad must understand how its work contributes to the complete product.

# 6. Mentor Daily Operating Routine

The standard TAP learning day runs from 9 AM to 6 PM.

| Time  | Activity                   | Mentor responsibility              |
| ----- | -------------------------- | ---------------------------------- |
| 9–10  | Communication and aptitude | Observe and coach                  |
| 10–11 | DSA and coding             | Conduct problem-solving practice   |
| 11–12 | Concept session            | Explain fundamentals               |
| 12–1  | Guided implementation      | Demonstrate and facilitate         |
| 1–2   | Lunch                      | —                                  |
| 2–4   | Project engineering        | Guide squad execution              |
| 4–5   | AI and engineering tools   | Demonstrate responsible AI use     |
| 5–6   | Review and reflection      | Assess, review and record progress |

The exact timetable can be adjusted, but the learning balance should remain practical.

**Recommended learning distribution:**

- 10% concept explanation.
- 20% mentor guidance and peer learning.
- 70% implementation, experimentation and practice.

## 6.1 Start-of-day routine

At the beginning of the day, ask:

1. What did you learn yesterday?
2. What did you implement?
3. What problem did you encounter?
4. What will you complete today?

Every student should be able to state a clear daily objective.

## 6.2 During implementation

Mentors should:

- Observe students while they work.
- Ask questions before giving answers.
- Identify students who are blocked.
- Encourage debugging before rewriting code.
- Check individual contributions.
- Review Git commits and pull requests.
- Record learning gaps.

## 6.3 End-of-day routine

Every student submits a short learning report:

- Concept learned.
- Code implemented.
- Problem encountered.
- Debugging approach.
- AI assistance used, if any.
- What was independently verified?
- Tomorrow's target.

A daily report should capture actual evidence, not merely attendance.

# 7. The TAP Teaching Method

Use the following six-step method for important technical topics.

## Step 1: Introduce a real-world problem

Example: An online retail application needs to display customer orders.

Ask:

"How can a customer retrieve only their own orders?"

## Step 2: Encourage thinking

Ask students:

- What data is required?
- Where is the data stored?
- What API should be created?
- How do we identify the customer?
- How do we prevent unauthorized access?

## Step 3: Explain the underlying concept

Introduce the relevant fundamentals:

- HTTP request and response.
- REST API.
- Authentication.
- Authorization.
- SQL query.
- Object-oriented design.

## Step 4: Demonstrate a small implementation

Use a simple example in C# and ASP.NET Core.

Explain every important decision.

## Step 5: Give an independent assignment

Ask students to implement another feature without copying the mentor's solution.

## Step 6: Evaluate understanding

Ask the student to explain:

- Why this approach was selected.
- What alternatives exist.
- What could fail.
- How the feature can be tested.

This process converts classroom exposure into engineering competence.

# 8. Mentoring Through the Five-Month Journey

## Month 1: Programming and Backend Foundations

**Mentor objective:** Build strong programming and engineering fundamentals.

Topics:

- Programming logic.
- Variables, conditions and loops.
- Functions and collections.
- OOP principles.
- SOLID fundamentals.
- Data structures and algorithms.
- SQL and database design.
- C# and ASP.NET Core Web API.

Mentor activities:

- Conduct daily coding exercises.
- Use debugging demonstrations.
- Review object-oriented designs.
- Give SQL problem-solving assignments.
- Ask students to build small APIs.
- Conduct individual programming assessments.

Expected evidence:

- Student can write a small program independently.
- Student can explain OOP concepts.
- Student can design simple database tables.
- Student can create and test an API.

## Month 2: Full-Stack Application Engineering

**Mentor objective:** Help students build complete applications.

Topics:

- React.
- TypeScript.
- Component design.
- API integration.
- Authentication.
- Authorization.
- Validation.
- Exception handling.
- Unit and integration testing.

Mentor activities:

- Review frontend/backend contracts.
- Conduct API design discussions.
- Introduce security scenarios.
- Review database access patterns.
- Conduct pull-request reviews.
- Assign complete user workflows.

Expected evidence:

- Student can build and explain a full-stack feature.
- Student understands client-server communication.
- Student can test and debug an application.

## Month 3: AI Application Engineering

**Mentor objective:** Move students from AI tool users to AI application builders.

Topics:

- LLM fundamentals.
- Prompt engineering.
- Context windows.
- Tokens.
- Model APIs.
- Structured outputs.
- Embeddings.
- Vector search.
- Retrieval-Augmented Generation.

Mentor activities:

- Demonstrate an LLM API integration.
- Compare prompt-only and retrieval-based approaches.
- Explain embedding generation.
- Review chunking strategies.
- Ask students to evaluate retrieval quality.
- Conduct RAG implementation exercises.

Expected evidence:

- Student can explain how an LLM application works.
- Student can integrate a model API.
- Student can build a basic RAG workflow.
- Student can identify hallucinations and retrieval failures.

## Month 4: AI Workflows, Quality and Deployment

**Mentor objective:** Build reliable and deployable AI-enabled applications.

Topics:

- Function calling.
- Tool integration.
- MCP fundamentals.
- Agent workflows.
- AI evaluation.
- AI security.
- Docker.
- CI/CD.
- Logging and monitoring.

Mentor activities:

- Review tool definitions and permissions.
- Test incorrect and malicious inputs.
- Evaluate retrieval and answer quality.
- Introduce automated test pipelines.
- Conduct deployment exercises.
- Review application logs and failures.

Expected evidence:

- Student can integrate approved tools.
- Student understands AI application risks.
- Student can test and deploy an application.

## Month 5: Product Delivery and Placement Readiness

**Mentor objective:** Transform project contributors into independent engineering candidates.

Topics:

- System design.
- Debugging.
- Performance.
- Security.
- Documentation.
- Technical communication.
- Coding interviews.
- Mock interviews.
- Product demonstrations.

Mentor activities:

- Conduct architecture reviews.
- Assign production-style defects.
- Organize technical interviews.
- Conduct individual project defense.
- Review portfolios and resumes.
- Organize final product demonstrations.

Expected evidence:

- A working project contribution.
- A deployable portfolio.
- An independently explainable codebase.
- Demonstrated interview readiness.

# 9. Mentor's Weekly Agile Responsibilities

TAP follows a six-day learning and delivery cycle.

| Day       | Activity                | Mentor responsibility                 |
| --------- | ----------------------- | ------------------------------------- |
| Monday    | Sprint planning         | Validate backlog and priorities       |
| Tuesday   | Design                  | Review requirements and architecture  |
| Wednesday | Development             | Observe implementation                |
| Thursday  | Integration             | Resolve dependencies                  |
| Friday    | Testing and code review | Review quality and defects            |
| Saturday  | Demo and retrospective  | Assess outcomes and plan improvements |

## 9.1 Sprint planning

Every sprint must have:

- Business problem.
- User stories.
- Acceptance criteria.
- Technical tasks.
- Responsible students.
- Definition of Done.
- Test scenarios.

Example user story:

"As a student, I want to ask questions about my learning material so that I can understand difficult concepts."

Acceptance criteria:

1. Student can submit a question.
2. System retrieves relevant learning material.
3. System generates an answer using retrieved context.
4. System displays supporting references.
5. System handles questions with no relevant context.
6. System records appropriate interaction details without exposing private information.

## 9.2 Definition of Done

A task is not complete merely because code has been written.

A feature is Done when:

- Requirements are understood.
- Implementation is completed.
- Code is committed and reviewed.
- Relevant tests pass.
- Error handling is considered.
- Documentation is updated.
- Feature is demonstrated.
- Student can explain the implementation.

# 10. Code Review Playbook

Code reviews are learning conversations, not fault-finding sessions.

## 10.1 Review checklist

| Area            | Questions                            |
| --------------- | ------------------------------------ |
| Correctness     | Does the code solve the problem?     |
| Readability     | Can another developer understand it? |
| Design          | Are responsibilities separated?      |
| Maintainability | Can the feature be extended?         |
| Security        | Is user data protected?              |
| Performance     | Are there obvious inefficiencies?    |
| Testing         | Are important scenarios covered?     |
| Error handling  | Are failures handled appropriately?  |

## 10.2 Review conversation

Avoid saying:

"Your code is wrong. Rewrite it."

Instead ask:

- What is the responsibility of this class?
- Why did you create this dependency?
- What happens if the database is unavailable?
- What happens when the API receives invalid input?
- Can you write a test for this behavior?
- Is there another design that is easier to maintain?

## 10.3 Review AI-generated code

When students use AI to generate code, ask them to:

1. Explain the generated implementation.
2. Identify assumptions made by the AI.
3. Verify API and framework behavior.
4. Run tests.
5. Check security implications.
6. Refactor where necessary.
7. Document what they learned.

Never accept "AI generated it" as an explanation.

# 11. AI Usage Guidelines for Mentors

AI is a learning accelerator, not a replacement for engineering judgment.

## Acceptable usage

- Understanding unfamiliar concepts.
- Exploring alternative designs.
- Generating test data.
- Creating initial code drafts.
- Explaining error messages.
- Reviewing code for potential issues.
- Generating documentation drafts.
- Exploring debugging approaches.

## Unacceptable learning behavior

- Submitting code that the student cannot explain.
- Copying entire AI-generated projects.
- Fabricating project contributions.
- Ignoring security concerns.
- Trusting generated answers without verification.
- Uploading confidential data or credentials to unauthorized AI services.

## The mentor's AI verification test

For an AI-assisted implementation, ask the student:

- What did you ask the AI?
- What output did it provide?
- What did you accept or reject?
- How did you verify the answer?
- What changes did you make?
- Can you implement a smaller version without AI?

**The objective is not to prohibit AI. The objective is to develop responsible AI-assisted engineers.**

# 12. Individual Student Assessment

Every student must be evaluated individually, even when working in a squad.

## 12.1 Competency scorecard

| Competency                       | Weight  |
| -------------------------------- | ------- |
| Programming and DSA              | 15      |
| OOP and software design          | 10      |
| Full-stack development           | 15      |
| AI and RAG engineering           | 15      |
| Testing and debugging            | 10      |
| System design                    | 10      |
| Project ownership and deployment | 10      |
| Communication and aptitude       | 10      |
| Teamwork and professionalism     | 5       |
| **Total**                        | **100** |

Use these scores to identify strengths and gaps, not to create a false sense of precision.

## 12.2 Four performance levels

| Level                        | Description                                                   |
| ---------------------------- | ------------------------------------------------------------- |
| Level 1 – Beginner           | Needs continuous guidance                                     |
| Level 2 – Developing         | Can complete tasks with assistance                            |
| Level 3 – Independent        | Can solve standard problems independently                     |
| Level 4 – Professional-ready | Can design, implement, test and explain solutions confidently |

## 12.3 Evidence required

For each competency, maintain evidence such as:

- Coding exercise.
- GitHub commit.
- Pull request.
- Test report.
- Design diagram.
- Project demonstration.
- Debugging exercise.
- Interview performance.
- Technical explanation.

Do not assess a student only through attendance or written tests.

# 13. Student Intervention and Remediation

Mentors must identify struggling students early.

## 13.1 Warning signs

- Repeated inability to solve basic coding exercises.
- Poor understanding of previously taught concepts.
- No meaningful GitHub contribution.
- Repeated missed sprint commitments.
- Dependence on copied or generated code.
- Inability to explain project work.
- Poor communication within the squad.
- Repeated absence or disengagement.

## 13.2 Remediation process

**Step 1 – Identify**

Use assessments, code reviews and observations to identify the gap.

**Step 2 – Diagnose**

Find the root cause.

Is it a conceptual gap, lack of practice, poor problem decomposition, communication difficulty or lack of discipline?

**Step 3 – Plan**

Create a short improvement plan with measurable outcomes.

**Step 4 – Coach**

Provide additional exercises, demonstrations and peer-learning opportunities.

**Step 5 – Reassess**

Give a fresh problem to verify independent understanding.

**Step 6 – Record**

Update the student's learning dashboard.

Example:

Student cannot implement a simple API endpoint independently.

Remediation:

- Revise HTTP fundamentals.
- Practice routing and model binding.
- Implement three small endpoints.
- Write API tests.
- Explain request-to-response flow.
- Complete a fresh individual assessment.

# 14. Mentor's Placement Readiness Responsibilities

Placement preparation starts in Month 1, not Month 5.

## Month-wise preparation

| Month   | Placement activity                              |
| ------- | ----------------------------------------------- |
| Month 1 | Programming fundamentals and communication      |
| Month 2 | OOP, SQL, API and full-stack interviews         |
| Month 3 | AI application concepts and project explanation |
| Month 4 | System design, testing and debugging            |
| Month 5 | Resume, mock interviews and technical defense   |

## 14.1 Target job roles

Depending on demonstrated competence, students may prepare for:

- Junior .NET Developer.
- Full-Stack Developer.
- AI Application Developer.
- AI-Enabled Full-Stack Developer.
- QA Automation Engineer.
- Junior Cloud or Platform Engineer.

Do not assign roles based only on student preference. Use project evidence and assessment results.

## 14.2 Mock interview responsibilities

Conduct three categories of interviews:

**Technical interview**

- C# and OOP.
- SQL.
- ASP.NET Core.
- APIs.
- DSA.
- AI application fundamentals.

**Project interview**

- Problem statement.
- Architecture.
- Personal contribution.
- Technical decisions.
- Testing.
- Deployment.
- Challenges and failures.

**HR and communication interview**

- Self-introduction.
- Learning attitude.
- Teamwork.
- Conflict resolution.
- Career goals.
- Professional communication.

A student must be able to explain their own project without relying on slides or memorized answers.

# 15. TFLMentor Dashboard – Mentor's Daily Instrument

Use TFLMentor to record student progress and mentoring evidence.

Recommended dashboard sections:

### Student profile

- Student information.
- Technical background.
- Target role.
- Current competency level.
- Individual improvement plan.

### Learning activity

- Attendance.
- Topics completed.
- Coding exercises.
- Assignments.
- Assessment scores.

### Engineering activity

- GitHub repositories.
- Commits and pull requests.
- Code review participation.
- Sprint tasks.
- Defects resolved.
- Test contributions.
- Deployment contributions.

### AI learning activity

- AI-assisted problem-solving.
- Prompt and reasoning quality.
- Output verification.
- RAG implementation.
- AI evaluation exercises.
- Security awareness.

### Employability

- Communication assessment.
- Aptitude performance.
- Coding interview performance.
- Technical mock interviews.
- Resume readiness.
- Project explanation.

## 15.1 Curiosity Journey

Capture meaningful student questions and concept connections.

Example:

Student asks: "Why should we use Scoped lifetime in ASP.NET Core?"

Mentor explores the connection:

Dependency Injection\
→ Service Lifetime\
→ Scoped Service\
→ DbContext\
→ Request Scope\
→ Thread Safety\
→ Captive Dependency\
→ Production Bug

The objective is to understand how a student's curiosity develops into engineering knowledge.

Do not measure curiosity merely by the number of questions. Measure the quality of exploration, experimentation and understanding.

# 16. Mentor Communication Guidelines

Mentors must create a respectful, professional and psychologically safe learning environment.

## Do

- Listen carefully.
- Encourage questions.
- Give constructive feedback.
- Appreciate genuine effort.
- Explain mistakes patiently.
- Treat all students fairly.
- Encourage independent thinking.
- Protect student privacy.
- Maintain professional boundaries.

## Do not

- Humiliate students.
- Compare students publicly.
- Use sarcasm to discourage questions.
- Favor particular students.
- Complete every assignment for students.
- Make unrealistic placement promises.
- Share private student assessment details unnecessarily.

## Feedback formula

Use this structure:

**Observation → Impact → Improvement → Next Action**

Example:

"Your API implementation works, but the controller contains database access and business logic. This makes the code harder to maintain. Separate the responsibilities into appropriate components. Refactor the endpoint and demonstrate the updated design tomorrow."

# 17. Mentor Meetings and Governance

## Daily mentor sync

Duration: 15 minutes.

Discuss:

- Student attendance.
- Learning progress.
- Blocked students.
- Sprint status.
- Integration issues.
- Today's mentoring priorities.

## Weekly mentor review

Duration: 45–60 minutes.

Discuss:

- Squad deliverables.
- Individual contributions.
- Assessment results.
- Code quality.
- Defect trends.
- Students needing intervention.
- Next week's learning priorities.

## Monthly program review

Review:

- Competency scorecards.
- Project milestones.
- Student feedback.
- Mentor effectiveness.
- Placement readiness.
- Curriculum gaps.
- Program risks.

The program coordinator should maintain an action register with an owner and due date for each significant issue.

# 18. Mentor Performance Indicators

Mentor performance should be measured by student growth and learning quality, not merely by hours spent teaching.

Suggested indicators:

| Indicator             | Evidence                             |
| --------------------- | ------------------------------------ |
| Concept clarity       | Student explanations and assessments |
| Practical learning    | Completed implementations            |
| Code quality          | Pull-request reviews                 |
| Student independence  | Reduced need for assistance          |
| Project delivery      | Sprint outcomes                      |
| Assessment quality    | Timely and consistent feedback       |
| Student development   | Improvement over time                |
| Placement preparation | Mock interview progress              |
| Collaboration         | Cross-squad integration              |

Suggested program targets should be reviewed against actual baseline data. They are improvement goals, not guarantees.

# 19. TAP Mentor Checklist

## Daily checklist

- Review the day's learning objectives.
- Check attendance and student engagement.
- Conduct coding and problem-solving practice.
- Explain concepts through practical examples.
- Observe individual implementation.
- Review project progress.
- Support blocked students.
- Check code quality and testing.
- Record learning evidence.
- Provide constructive feedback.

## Weekly checklist

- Review sprint backlog.
- Validate acceptance criteria.
- Conduct design reviews.
- Review pull requests.
- Check individual contributions.
- Conduct squad demonstrations.
- Update competency scorecards.
- Identify students requiring remediation.
- Conduct retrospective.
- Prepare the next sprint.

## Monthly checklist

- Evaluate student competency.
- Review project milestones.
- Conduct individual technical discussions.
- Review communication and aptitude.
- Update target-role readiness.
- Review mentor feedback.
- Identify curriculum improvements.
- Prepare a monthly progress report.

# 20. The TAP Mentor's Classroom Conversation

A mentor should not begin every class with a presentation.

Sometimes begin with a question.

**Mentor:** "Suppose a customer asks our retail application for an order status. How will our system answer?"

**Student:** "We will create an API."

**Mentor:** "Good. What information does that API need?"

**Student:** "The order ID."

**Mentor:** "Can any customer provide any order ID and see another customer's order?"

**Student:** "No, we need authentication and authorization."

**Mentor:** "Excellent. Where should we validate the customer?"

**Student:** "At the API boundary, using the authenticated user's identity."

**Mentor:** "Now design the endpoint. Then implement it, test it and demonstrate what happens when someone tries to access another customer's order."

This is the TAP mentoring approach:

Problem → Thinking → Design → Implementation → Testing → Reflection.

# 21. The Mentor's Most Important Rule

A student who watches a mentor write code may understand the demonstration.

A student who writes code with guidance may understand the implementation.

But a student who independently solves a new problem, explains the design, handles failure, tests the result and improves the solution has developed engineering competence.

**Our goal is to move every student from observation to participation, from participation to independence, and from independence to professional responsibility.**

# 22. The Transflower Mentor Commitment

As a TAP mentor, I commit to:

1. Teach fundamentals before tools and frameworks.
2. Connect every important concept with practical application.
3. Encourage curiosity, experimentation and independent thinking.
4. Use AI responsibly as a learning accelerator.
5. Evaluate individual competence fairly.
6. Provide timely and constructive feedback.
7. Help every student identify and overcome learning gaps.
8. Promote collaboration, discipline and professional ethics.
9. Prepare students to explain and defend their engineering decisions.
10. Never confuse project completion with individual learning.

---

## Final Message to Every TAP Mentor

We are not training students merely to write code.

We are helping them understand problems, design solutions, build products, test assumptions, use AI responsibly and take ownership of engineering outcomes.

A framework can be learned. A programming language can be practiced. An AI tool can generate code.

But the ability to think, question, design, debug, communicate and take responsibility must be developed through deliberate mentoring.

**At Transflower, our success is not measured only by how many applications students build. It is measured by how independently they can build the next application after leaving TAP.**

**Transflower Learning Pvt. Ltd.**\
*Learn. Apply. Build. Deploy. Grow.*

## **Recommended next step**

Use this playbook alongside the Curriculum Handbook and create a **TAP Mentor Daily Execution Kit** containing daily lesson templates, student observation sheets, code-review forms, sprint review templates and individual remediation plans. This will turn the playbook into a consistent operating system for all TAP mentors.