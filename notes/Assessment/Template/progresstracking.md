# **Reference Solution: Education & EdTech GCC Feature Engineering**

## **Feature: AI-Powered Student Learning Gap Analysis**

Reference implementation for TAP students

Dear Students,

Let's take one business capability from our Education & EdTech GCC Capability Framework and understand how an industry engineering team converts it into a working software solution.

We will use the **Progress Tracking** business capability.

Our objective is not simply to build a dashboard. We want to solve a real education business problem.

## **1. Business capability**

**Progress Tracking**

An education organization wants to understand whether students are acquiring the expected skills and competencies during their learning journey.

The organization needs to identify:

- What has a student learned?
- Which concepts does the student understand?
- Which concepts are weak?
- What learning gaps exist?
- What action should a mentor recommend?
- Is the student improving over time?

## **2. Identify the feature**

**Feature: Student Learning Gap Analysis**

Business requirement:

"As a mentor, I want to identify learning gaps in a student's programming skills so that I can recommend appropriate learning activities and improve the student's performance."

Let's consider a student learning C# and Object-Oriented Programming. The student has completed five assessments.

## **Sample student performance**

**Student: Rahul**

C# Foundation

# **82%**

Overall assessment score

# **2**

Identified learning gaps

| Skill              | Score | Status            |
| ------------------ | ----- | ----------------- |
| Variables          | 90%   | Strong            |
| Control Statements | 85%   | Strong            |
| OOP                | 55%   | Needs improvement |
| Collections        | 75%   | Developing        |
| Exception Handling | 45%   | Needs improvement |

Now the mentor can see that Rahul is performing reasonably well overall, but has specific weaknesses in OOP and Exception Handling.

**Important:** An overall score alone cannot reveal a student's actual learning gaps.

## **3. Convert business requirement into engineering requirements**

Before writing code, the engineering team prepares the feature specification.

**User story**

As a mentor, I want to view a student's skill-wise performance and identified learning gaps so that I can create a personalized improvement plan.

**Acceptance criteria**

| ID   | Acceptance criteria                                      |
| ---- | -------------------------------------------------------- |
| AC01 | Mentor can select a student.                             |
| AC02 | System displays skill-wise assessment scores.            |
| AC03 | System identifies skills below the configured threshold. |
| AC04 | System displays evidence from assessments.               |
| AC05 | System recommends learning activities.                   |
| AC06 | Mentor can review and approve recommendations.           |
| AC07 | Student can view the approved improvement plan.          |
| AC08 | System tracks subsequent performance.                    |

Business rule:

- Score 80% and above: Strong
- Score 60–79%: Developing
- Score below 60%: Needs improvement

These are illustrative thresholds. An education organization should configure them according to its curriculum and assessment policy.

## **4. Design the solution architecture**

Now let's think like product engineers.

How will we build this feature?

## **Student Learning Gap Analysis – Architecture**

**React Frontend**

Mentor Dashboard | Student Progress | Improvement Plan

HTTPS / REST API

**ASP.NET Core Web API (.NET 10)**

Authentication | Authorization | Business Logic

**Progress Service**

Skill scores and gaps

**Recommendation Service**

Learning activities

**MySQL Database**

Students | Skills | Assessments | Results | Learning Plans

**AI Learning Intelligence (Optional)**

LLM + RAG + Learning Resources + Recommendation Generation

AI assists with recommendations. The core score calculation and gap identification remain deterministic and auditable.

**Technology stack**

| Layer          | Technology                |
| -------------- | ------------------------- |
| Frontend       | React + TypeScript        |
| Backend        | C# + ASP.NET Core Web API |
| Database       | MySQL                     |
| ORM            | Entity Framework Core     |
| Authentication | JWT + Role-Based Access   |
| AI             | LLM + RAG                 |
| Testing        | Pytest + Playwright       |
| Deployment     | Docker + CI/CD            |

## **5. Design the database**

A good engineer thinks about the data before implementing the feature. We need to represent students, skills, assessments and learning outcomes.

**Proposed relational model**

**Students**

StudentId (PK), Name, Email, BatchId

**Skills**

SkillId (PK), SkillName, Description

**Assessments**

AssessmentId (PK), Title, AssessmentDate

**AssessmentResults**

ResultId (PK), StudentId (FK), AssessmentId (FK), Score

**SkillAssessmentResults**

Id (PK), ResultId (FK), SkillId (FK), Score

**LearningActivities**

ActivityId (PK), SkillId (FK), Title, ResourceUrl

**LearningPlans**

PlanId (PK), StudentId (FK), MentorId, Status

**LearningPlanItems**

Id (PK), PlanId (FK), ActivityId (FK), DueDate, Status

Notice the important relationship:

- One student can have multiple assessment results.
- One assessment can evaluate multiple skills.
- One skill can be evaluated in multiple assessments.
- One student can have multiple learning plans over time.

This is how we move from simple database CRUD operations to domain modelling.

## **6. Implement the business logic**

Now let's implement the most important part: identifying learning gaps.

**C# domain model**

```
public class SkillPerformance
{
    public int SkillId { get; set; }

    public string SkillName { get; set; }
        = string.Empty;

    public decimal Score { get; set; }
}
```

**Business logic**

```
public class LearningGapAnalyzer
{
    public string GetSkillStatus(decimal score)
    {
        if (score >= 80)
            return "Strong";

        if (score >= 60)
            return "Developing";

        return "Needs Improvement";
    }

    public List<SkillPerformance> IdentifyGaps(
        List<SkillPerformance> skills)
    {
        return skills
            .Where(s => s.Score < 60)
            .ToList();
    }
}
```

**Example execution**

```
var skills = new List<SkillPerformance>
{
    new() { SkillName = "Variables", Score = 90 },
    new() { SkillName = "Control Statements", Score = 85 },
    new() { SkillName = "OOP", Score = 55 },
    new() { SkillName = "Collections", Score = 75 },
    new() { SkillName = "Exception Handling", Score = 45 }
};

var analyzer = new LearningGapAnalyzer();

var gaps = analyzer.IdentifyGaps(skills);

foreach (var gap in gaps)
{
    Console.WriteLine($"{gap.SkillName}: {gap.Score}% - Needs Improvement"
    );
}
```

Expected output:

```
OOP: 55% - Needs Improvement
Exception Handling: 45% - Needs Improvement
```

This is the first working version of our business capability.

## **7. Introduce AI-powered recommendations**

Now we can make the feature intelligent.

Suppose the system identifies two learning gaps:

- OOP: 55%
- Exception Handling: 45%

We maintain a learning resource repository.

| Skill              | Recommended activity                          |
| ------------------ | --------------------------------------------- |
| OOP                | Practice encapsulation and inheritance        |
| OOP                | Implement a banking application using classes |
| Exception Handling | Understand try-catch-finally                  |
| Exception Handling | Build an exception-handling lab               |

The AI recommendation service receives structured information.

**Sample AI input**

```
{
  "student": "Rahul",
  "learningGaps": [
    {
      "skill": "OOP",
      "score": 55
    },
    {
      "skill": "Exception Handling",
      "score": 45
    }
  ],
  "objective": "Improve C# programming skills",
  "availableResources": [
    "OOP learning module",
    "Exception handling tutorial",
    "Hands-on programming exercises"
  ]
}
```

**Expected AI recommendation**

```
Student Learning Improvement Plan

1. OOP
   - Revise encapsulation.
   - Practice inheritance.
   - Build a banking application.
   - Complete a practical assessment.

2. Exception Handling
   - Understand exception hierarchy.
   - Practice try-catch-finally.
   - Implement custom exceptions.
   - Complete exception-handling exercises.

Recommended review: 7 days.
```

The AI should recommend only relevant, approved learning resources. It should not independently change assessment scores or declare a student competent.

The mentor reviews and approves the improvement plan.

## **8. Design the user interface**

This is what the mentor should experience.

**TFLMentor – Student Progress**

Sample UI

Selected student

# **Rahul Sharma**

Batch: TAP 2026 | Track: .NET Full Stack

# **82%**

Overall score

# **2**

Skill gaps

# **5**

Skills tracked

**Skill performance**

Variables

90%

Control Statements

85%

OOP

55%

Collections

75%

Exception Handling

45%

**Recommended mentor actions**

**OOP improvement**

Assign inheritance and encapsulation lab.

**Exception Handling**

Assign custom exception exercise.

Pending mentor approval

Illustrative dashboard; sample student data.

## **9. Test the feature**

A professional GCC engineering team does not stop after writing code.

It validates the feature.

**Sample test scenarios**

| Test ID | Scenario                             | Expected result               |
| ------- | ------------------------------------ | ----------------------------- |
| TC001   | Student scores 90%                   | Strong                        |
| TC002   | Student scores 70%                   | Developing                    |
| TC003   | Student scores 45%                   | Learning gap                  |
| TC004   | Student has no assessment            | No performance data available |
| TC005   | Mentor opens another batch's student | Access denied if unauthorized |
| TC006   | AI service unavailable               | Core gap analysis still works |
| TC007   | Mentor approves improvement plan     | Plan becomes approved         |

We can automate these scenarios using:

- Unit testing with xUnit.
- API testing with Pytest.
- Browser testing with Playwright.
- Integration testing with a test database.

## **10. Define the Definition of Done**

Before declaring this feature complete, the engineering squad must demonstrate:

- Business requirement documented.
- User stories and acceptance criteria approved.
- Database designed and implemented.
- REST APIs developed.
- Skill-gap calculation implemented.
- Mentor dashboard integrated.
- Learning recommendations generated from approved resources.
- Unit and integration tests passed.
- Playwright automation completed.
- Role-based access verified.
- Application deployed to a test environment.
- Working product demonstrated to the mentor.

## **11. Your engineering assignment**

Now I want you to implement this feature as a Transflower TAP squad.

## **12-day engineering sprint**

Squad execution checklist

## **0/7**

**Business Analysis**

Business AnalystDay 1–2

**Database and API Design**

Backend EngineerDay 3–4

**Backend Development**

C# DeveloperDay 5–7

**Frontend Development**

React DeveloperDay 5–8

**AI Recommendation Integration**

AI EngineerDay 9–10

**Automation Testing**

QA EngineerDay 9–11

**Integration and Deployment**

Entire SquadDay 12

## **12. How will we assess your engineering skills?**

| Assessment dimension               | Weight  |
| ---------------------------------- | ------- |
| Domain and business understanding  | 15      |
| Requirement analysis and design    | 15      |
| Database and backend engineering   | 20      |
| Frontend engineering               | 10      |
| AI integration and responsible use | 15      |
| Testing and quality                | 15      |
| Deployment and demonstration       | 10      |
| **Total**                          | **100** |

A working application is important, but your ability to explain your engineering decisions is equally important.

## **Final mentor message**

Students, observe the journey we have completed.

We started with a business problem:

*How can an education organization identify student learning gaps?*

We converted it into a business capability, identified a feature, wrote a user story, defined acceptance criteria, designed the architecture, created the database, implemented business logic, introduced AI recommendations, built a user interface and designed test cases.

This is the product engineering lifecycle.

Notice that we did not begin with C#, React or an AI prompt.

We began with the business problem.

**This is how engineers work in mature GCC product engineering teams.**

Remember:

> A programmer implements a requirement.\
> An engineer designs a solution.\
> A product engineer understands the business outcome and takes ownership of delivering it.

**At Transflower, learn to become the third one.**

— Transflower Mentor

*My recommendation: Use this feature as the reference template for every TAP squad. Ask students to follow the same engineering lifecycle when developing Attendance, Assessment, Mentor Guidance, Placement Readiness and AI Mentor Assistant features.*