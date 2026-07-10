CareerCraft AI Engineering Design Specification
PART 2
AI Memory Architecture & Career DNA Engine
1. Philosophy

One mistake almost every AI startup makes is believing:

Chat History == Memory

It isn't.

Chat history is merely a transcript.

Humans don't remember conversations word-for-word. They remember conclusions, facts, preferences, and significant events.

CareerCraft AI should emulate this.

The system should progressively transform raw conversation into structured knowledge.

2. The Three-Brain Model

CareerCraft AI consists of three conceptual "brains."

                    User
                      │
                      ▼
              Conversation Layer
                      │
                      ▼
         ┌─────────────────────────┐
         │ Short-Term Working Brain│
         └─────────────────────────┘
                      │
        Memory Extraction Pipeline
                      │
                      ▼
         ┌─────────────────────────┐
         │ Long-Term Memory Brain  │
         └─────────────────────────┘
                      │
           Retrieval Engine
                      │
                      ▼
         ┌─────────────────────────┐
         │ Reasoning Brain (LLM)   │
         └─────────────────────────┘
Responsibilities

Short-Term Brain

Current conversation
Recent AI outputs
Temporary reasoning
Active interview state

Long-Term Brain

User profile
Skills
Preferences
Career DNA
Progress
Historical milestones
Summaries
Embeddings

Reasoning Brain

Gemini only.

Stateless.

Never stores memory.

3. Memory Lifecycle

Every message follows the same lifecycle.

User Message

↓

Classification

↓

Importance Detection

↓

Information Extraction

↓

Entity Extraction

↓

Summarization

↓

Embedding

↓

Database Storage

↓

Profile Update

↓

Career DNA Update

The LLM should never receive the raw transcript by default.

4. Memory Classification

Every message should be classified.

Example:

"I love backend development."

Classification:

Preference
Career Interest
Skill Direction

Example

"I completed CS50."

Classification

Achievement
Certification
Progress

Example

"I have only two hours every day."

Classification

Availability
Constraint

Example

"I hate mathematics."

Classification

Weakness
Preference
Risk
5. Memory Importance Score

Every memory receives a score.

0.0

↓

1.0

Example

Hello

0.02

Ignore.

I want to become an ML Engineer.

0.98

Permanent memory.

My internship starts next week.

0.87

Store.

Nice weather today.

0.01

Discard.

6. Career DNA

Career DNA is the heart of CareerCraft.

Instead of treating users as chat logs,

represent them as structured intelligence.

Career DNA

Identity

Career Goals

Current Role

Dream Role

Experience

Skill Inventory

Skill Confidence

Projects

Portfolio

Certificates

Education

Learning Style

Learning Speed

Interview Readiness

Communication

Problem Solving

Motivation

Confidence

Time Availability

Financial Constraints

Preferred Companies

Preferred Industries

Preferred Technologies

Strengths

Weaknesses

Interests

Behavior Patterns

Productivity

Recent Growth

Long-Term Goals

Risk Factors
7. Career DNA Confidence

Every field has confidence.

Example

Programming

Python

92%

SQL

61%

Statistics

48%

Deep Learning

21%

The AI knows what it knows.

It also knows what it doesn't know.

8. Interview Engine

The AI doesn't ask random questions.

It fills missing Career DNA.

Missing

↓

Programming

↓

Ask programming question.

Missing

↓

Time Availability

↓

Ask schedule.

Missing

↓

Interview Experience

↓

Ask interview questions.

The interview ends when the minimum confidence threshold is reached.

For example

Overall Career DNA Confidence

91%
9. Dynamic Question Generation

Questions should be generated adaptively.

Example

User

I want to become an AI Engineer.

AI should not ask:

"What is your favorite programming language?"

Instead:

How much Python have you written?

Have you trained ML models?

Have you deployed anything?

What math topics are comfortable?

Do you enjoy research or engineering?

How much time weekly can you dedicate?

What is your target timeline?

Have you built projects?

Every answer narrows uncertainty.

10. Memory Types

CareerCraft should maintain multiple memory categories.

Identity Memory
Name

Country

Timezone

Language
Career Memory
Dream Job

Target Salary

Target Company

Target Industry
Skill Memory
Python

SQL

React

Flutter

Machine Learning

Git

Docker

Linux
Behavioral Memory
Learns visually

Likes projects

Avoids theory

Studies at night

Burns out easily
Progress Memory
Finished Python

Completed DSA

Mock Interview

Internship
Reflection Memory
User struggles with confidence.

User rushes projects.

User learns faster using videos.
11. Memory Compression

Never send everything.

Compress.

Instead of

100 chat messages

Store

Summary

The user prefers project-based learning.

Strong Python.

Weak Statistics.

Target AI Engineer.

Studies 3 hours/day.

The summary evolves.

12. Semantic Memory

Every important memory receives an embedding.

Example

Memory

"I enjoy robotics."

Embedding

↓

Vector Database

Later

User asks

Should I learn ROS?

Retrieval finds

Robotics preference.

Automatically.

13. Retrieval Pipeline
User asks

↓

Intent Detection

↓

Query Expansion

↓

Embedding Search

↓

Top K Memories

↓

Relevance Ranking

↓

Context Builder

↓

Gemini

Only relevant memories are sent.

14. Context Builder

Each LLM request should assemble context like this:

System Prompt

+

Career DNA Summary

+

Relevant Memories

+

Current Roadmap State

+

Unlocked Nodes

+

Current Conversation

+

User Request

Not:

Entire Chat History
15. AI Reflection Engine

Every few interactions, the AI performs a self-review.

Questions include:

What new facts were learned?
Did the user's goals change?
Are any stored facts outdated?
Has confidence improved?
Should the roadmap be revised?

This keeps the profile current without requiring the user to repeat information.

16. Memory Conflict Resolution

Users may contradict earlier statements.

Example:

January:

"I want to become a Data Scientist."

June:

"I actually enjoy Backend Engineering much more."

Do not overwrite blindly.

Instead:

Mark the old preference as historical.
Increase confidence in the new preference if reinforced.
Trigger a roadmap review.

This preserves the user's evolution rather than erasing it.

17. Event Timeline

Store major milestones as immutable events.

Examples:

Started internship
Completed AWS certification
Built first Flutter app
Failed first technical interview
Received job offer
Changed target role

The roadmap can use these events to explain future recommendations.

18. Memory Expiration

Not every memory should last forever.

Examples:

Temporary availability ("2 hours/day during exams") should expire or be updated.
Permanent traits ("Prefers hands-on learning") should persist until contradicted.

Assign each memory a lifespan:

Permanent
Long-term
Temporary
Session-only
19. Personalization Score

Rather than assuming the AI is personalized, quantify it.

Example:

Career DNA completeness: 93%
Skill confidence coverage: 88%
Behavioral understanding: 76%
Learning style certainty: 91%
Goal stability: 84%

These metrics can determine whether to continue interviewing or begin roadmap generation.

20. Guiding Principle

The system should always behave according to this rule:

Conversations produce memories. Memories produce understanding. Understanding produces decisions. The LLM performs reasoning, not remembering.

End of Part 2