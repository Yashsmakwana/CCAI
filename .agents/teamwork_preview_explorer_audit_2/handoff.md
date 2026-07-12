# Handoff Report: AI / Node Expansion (R2) & Progression / Pacing System (R3) Design

This report outlines the detailed architecture and designs for the AI-assisted Node Expansion Contract (R2) and the Progression & Pacing Systems (R3) for CareerCraft AI MVP Day 4.

---

## 1. Observation

Direct code observations from the repository (`D:\Projects\CCAI`):

*   **AI Providers & Reliability Pipeline**:
    *   `app/lib/core/ai/domain/ai_provider_client.dart` lines 3-7 defines the exceptions and categorization of failures:
        ```dart
        enum AIFailureType {
          nonRetryable,
          transient,
          validation,
        }
        ```
    *   `app/lib/core/ai/data/openrouter_provider_client.dart` lines 48-75 maps Dio network exceptions and status codes to the domain exceptions. For example, 401/403 are categorized as `nonRetryable`, while 429 (Rate Limits) and 5xx are categorized as `transient` with `retryAfter` duration support.
    *   `app/lib/features/career_path/data/repositories/default_ai_coach_repository.dart` lines 30-72 implements the exponential backoff with jitter and transient retries inside `_generateTextWithRetry`.
    *   `DefaultAICoachRepository` lines 135-189 implements the schema repair logic inside `generateRoadmapSkeleton` but **completely lacks it** for `expandNodeDetail` (lines 194-218).
*   **Prompt Contracts**:
    *   `app/lib/features/career_path/data/ai/prompts/node_expansion_prompt.dart` lines 1-10 shows that the current node expansion prompt is rudimentary, only returning `deepDetail` and `tasks`:
        ```dart
        const String nodeExpansionSystemPrompt = '''
        You are an expert technical mentor.
        Given a Roadmap Node and the user's Career DNA, expand the node into deep detail and a list of actionable tasks.
        The JSON must follow exactly this contract:
        {
          "deepDetail": "string",
          "tasks": ["string", "string"]
        }
        Output ONLY valid JSON.
        ''';
        ```
*   **Progression and Validation**:
    *   `app/lib/features/career_path/application/generate_roadmap_use_case.dart` lines 136-155 checks for cyclical dependencies using DFS on generation. Prerequisite relations are initialized statically where `isUnlocked = prerequisiteIds.isEmpty` (line 94).
    *   `app/lib/features/career_path/domain/entities/roadmap_node.dart` lines 1-28 shows that `RoadmapNode` is represented with `isUnlocked` and `isCompleted` flags, but currently lacks fields for `resources`, `milestones`, or `baseEffortHours`.

---

## 2. Logic Chain

*   **R2: AI Reliability and Node Expansion Contract**:
    *   *Premise*: The existing reliability pipeline handles network retries and schema repair successfully for skeleton roadmap generation, but does not protect the node expansion endpoint against malformed JSON or schema drift.
    *   *Deduction*: We must extend the `RoadmapNode` domain entity to support expanded learning structures (resources, milestones, effort hours).
    *   *Deduction*: We must design a Draft-07 JSON schema and update the node expansion prompt to instruct the LLM to output these detailed nodes.
    *   *Deduction*: We must port the repair loop logic to `expandNodeDetail` to handle parsing failures, verifying that the returned node title matches the requested node to prevent model hallucinations.
*   **R3: Progression State Machine**:
    *   *Premise*: Users progress dynamically. Completing a node must automatically unlock descendant nodes, and reopening a completed node must protect downstream nodes from invalid states.
    *   *Deduction*: The progression states (`LOCKED`, `UNLOCKED`, `COMPLETED`) should be governed by a deterministic state machine. We recommend blocking uncompletion of a node (Option 1) if downstream dependents are already completed, preserving graph integrity.
    *   *Deduction*: To verify acyclicity dynamically (e.g. if custom node editing is introduced), a three-color DFS cycle detector provides $O(|V| + |E|)$ complexity.
*   **R3: Pacing System**:
    *   *Premise*: Calculating node durations via LLM roadmap regeneration is expensive, slow, and non-deterministic.
    *   *Deduction*: If we require the LLM to provide a raw numerical `baseEffortHours` during node generation/expansion, we can schedule the roadmap deterministically on the client using a Directed Acyclic Graph (DAG) topological sort and the Critical Path Method (CPM).
    *   *Deduction*: By comparing the critical path length (in hours) to the user's `availableHoursPerWeek` and `targetDeadline`, we can calculate a scaling factor $\alpha$. We then mathematically compress or decompress node durations and required weekly hours, flagging "High Intensity" steps without any AI invocation.

---

## 3. Caveats

*   **Pacing Constraints**: The pacing system assumes that the user's effort is evenly distributable across the week. In practice, learning happens in discrete chunks, but mathematical pacing provides an excellent structural guide.
*   **Pacing Decompression**: If a target deadline is comfortably far ($\alpha \ge 1.0$), we present two options: either decompress/stretch the schedule so that the user works at a lower intensity over the full duration, or schedule nominal durations and finish early. We have designed the algorithm to support both strategies.
*   **Database Constraints**: Local storage models (e.g., Isar models like `RoadmapNodeIsar`) must be updated alongside the `RoadmapNode` entity to persist the new fields.

---

## 4. Conclusion & Core Designs

### R2: AI / Node Expansion Design

#### A. Target JSON Schema (Draft-07 Syntax)
```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "title": "NodeExpansionResponse",
  "type": "object",
  "properties": {
    "title": {
      "type": "string",
      "description": "The exact title of the node being expanded for verification."
    },
    "description": {
      "type": "string",
      "description": "Deep detailed explanation of the topics, learning objectives, and concepts."
    },
    "timeEstimation": {
      "type": "object",
      "properties": {
        "baseEffortHours": {
          "type": "integer",
          "minimum": 1,
          "description": "Estimated nominal hours of focused study required to complete this node."
        }
      },
      "required": ["baseEffortHours"]
    },
    "tasks": {
      "type": "array",
      "items": {
        "type": "string"
      },
      "minItems": 3,
      "description": "List of concrete, actionable learning tasks the user must complete."
    },
    "resources": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "title": { "type": "string" },
          "type": { 
            "type": "string", 
            "enum": ["documentation", "article", "video", "course", "exercise", "book"] 
          },
          "description": { "type": "string" },
          "recommendedUrl": { "type": "string" }
        },
        "required": ["title", "type", "description"]
      },
      "minItems": 1,
      "description": "Recommended high-quality learning resources."
    },
    "milestones": {
      "type": "array",
      "items": {
        "type": "string"
      },
      "minItems": 1,
      "description": "Verifiable deliverables or assessment criteria to mark completion."
    }
  },
  "required": ["title", "description", "timeEstimation", "tasks", "resources", "milestones"]
}
```

#### B. Proposed Entity Updates
We propose updating the `RoadmapNode` and introducing a value object `RoadmapResource` in `roadmap_node.dart`:
```dart
class RoadmapResource {
  final String title;
  final String type;
  final String description;
  final String? recommendedUrl;

  const RoadmapResource({
    required this.title,
    required this.type,
    required this.description,
    this.recommendedUrl,
  });
}

// In RoadmapNode class:
class RoadmapNode {
  // Existing fields...
  final String id;
  final String title;
  final String briefDescription;
  final String whyThisMatters;
  final String estimatedDuration;
  final List<String> skillTags;
  final List<String> prerequisiteIds;
  final bool isUnlocked;
  final bool isCompleted;
  
  // Expanded fields updated for R2:
  final String? deepDetail;
  final List<String> tasks;
  final List<RoadmapResource> resources;
  final List<String> milestones;
  final int? baseEffortHours;
  
  RoadmapNode({
    required this.id,
    required this.title,
    required this.briefDescription,
    required this.whyThisMatters,
    required this.estimatedDuration,
    this.skillTags = const [],
    this.prerequisiteIds = const [],
    this.isUnlocked = false,
    this.isCompleted = false,
    this.deepDetail,
    this.tasks = const [],
    this.resources = const [],
    this.milestones = const [],
    this.baseEffortHours,
  });
  
  // Update copyWith to match new fields...
}
```

#### C. Verification & Validation Repair Loop
We implement a conversational repair loop in `DefaultAICoachRepository.expandNodeDetail` to feed validation failure logs directly back to the LLM:

```dart
  @override
  Future<RoadmapNode> expandNodeDetail(RoadmapNode node, CareerDNA dna) async {
    final config = await _configRepo.getConfig();
    if (config == null) throw Exception('AI Configuration not found');
    final apiKey = await _getApiKey(config.provider.name);

    final initialUserPrompt = 'Expand Node: ${node.title} for Role: ${dna.targetRole}';
    final history = <Map<String, String>>[];
    String currentUserPrompt = initialUserPrompt;
    int repairAttempts = 0;
    const int maxRepairAttempts = 3;

    while (true) {
      repairAttempts++;
      String response = '';
      try {
        response = await _generateTextWithRetry(
          config: config,
          apiKey: apiKey,
          systemPrompt: nodeExpansionSystemPrompt,
          userPrompt: currentUserPrompt,
          history: history,
        );

        final json = _decodeObject(response);
        
        // Safety: verify that the returned JSON belongs to the correct node
        final returnedTitle = _requiredString(json, 'title');
        if (returnedTitle.trim().toLowerCase() != node.title.trim().toLowerCase()) {
          throw FormatException('The returned JSON is for a different topic: "$returnedTitle" (expected "${node.title}")');
        }

        final timeEst = _requiredObject(json, 'timeEstimation');
        final baseEffort = _requiredInt(timeEst, 'baseEffortHours');
        
        final parsedResources = _requiredList(json, 'resources').map((r) {
          final resObj = _asObject(r, 'resource');
          return RoadmapResource(
            title: _requiredString(resObj, 'title'),
            type: _requiredString(resObj, 'type'),
            description: _requiredString(resObj, 'description'),
            recommendedUrl: _optionalString(resObj, 'recommendedUrl'),
          );
        }).toList();

        return node.copyWith(
          deepDetail: _requiredString(json, 'description'),
          tasks: _requiredStrings(json, 'tasks'),
          resources: parsedResources,
          milestones: _requiredStrings(json, 'milestones'),
          baseEffortHours: baseEffort,
        );
      } catch (error) {
        if (error is AIFailure && error.type == AIFailureType.nonRetryable) {
          rethrow;
        }

        if ((error is FormatException || (error is AIFailure && error.type == AIFailureType.validation)) &&
            repairAttempts < maxRepairAttempts) {
          
          final sanitizedDescription = error.toString().replaceAll(RegExp(r'Exception: |FormatException: '), '');
          
          // Build conversation log to feed back
          history.add({'role': 'user', 'content': currentUserPrompt});
          history.add({'role': 'assistant', 'content': response});

          currentUserPrompt = '''
Your previous response violated the required output contract:
- $sanitizedDescription

Return the complete corrected node expansion object matching the schema.
Return JSON only.
Do not wrap in markdown code blocks.
Do not add any explanations or notes.''';
          continue;
        }

        if (error is FormatException) {
          throw AIFailure(
            'Validation failed: ${error.message}',
            AIFailureType.validation,
          );
        }
        rethrow;
      }
    }
  }

  int _requiredInt(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is! int) throw FormatException('$key must be an integer.');
    return value;
  }
```

---

### R3: Progression & Pacing Design

#### A. Progression State Machine

The progression model consists of three states:
1.  **LOCKED**: Prerequisite nodes are not completed. The UI renders this node in a disabled state, blocking expansion.
2.  **UNLOCKED**: All prerequisite nodes are completed. The node can be expanded and completed.
3.  **COMPLETED**: The user has checked off this node.

##### State Transition Rules

| Initial State | Event / Trigger | Target State | Logic / Actions |
| :--- | :--- | :--- | :--- |
| **LOCKED** | Prerequisites Satisfied | **UNLOCKED** | Triggered automatically when all prerequisites are in the `COMPLETED` state. Sets `isUnlocked = true`. |
| **UNLOCKED** | Complete Node | **COMPLETED** | Sets `isCompleted = true`. Fires a cascading unlock check on all direct downstream dependents. |
| **COMPLETED** | Reopen Node (Option 1) | **UNLOCKED** | **UX Guard**: Checked first. If any downstream dependents are already `COMPLETED`, block reopening and warn the user. If dependents are not complete, set `isCompleted = false` and cascade lock downstream nodes back to `LOCKED`. |
| **COMPLETED** | Reopen Node (Option 2) | **UNLOCKED** | **Recursive Force Reset**: Set `isCompleted = false` and recursively reset all transitive dependents to `isCompleted = false` and `isUnlocked = false`. |

##### Dependency Cascade Implementation
When a node is marked `COMPLETED` or reopened, we run the following logic to update the roadmap states:
```dart
void evaluateRoadmapState(Roadmap roadmap) {
  final allNodes = roadmap.stages.expand((s) => s.nodes).toList();
  final nodeMap = {for (var n in allNodes) n.id: n};

  // Evaluate unlock criteria
  bool updated = true;
  while (updated) {
    updated = false;
    for (final node in allNodes) {
      if (node.isCompleted) continue;

      // A node is unlocked if all its prerequisites are completed
      final shouldBeUnlocked = node.prerequisiteIds.isEmpty ||
          node.prerequisiteIds.every((prereqId) => nodeMap[prereqId]?.isCompleted == true);

      if (node.isUnlocked != shouldBeUnlocked) {
        nodeMap[node.id] = node.copyWith(isUnlocked: shouldBeUnlocked);
        updated = true;
      }
    }
  }
}
```

##### Acyclic Prerequisite DFS Verification (Three-Color Graph Coloring)
To detect cycles in $O(|V| + |E|)$ complexity:
```dart
enum NodeColor { white, gray, black }

bool hasCycle(List<RoadmapNode> nodes) {
  final adjList = <String, List<String>>{for (var n in nodes) n.id: n.prerequisiteIds};
  final colors = <String, NodeColor>{for (var n in nodes) n.id: NodeColor.white};

  bool dfs(String nodeId) {
    colors[nodeId] = NodeColor.gray;
    
    final prereqs = adjList[nodeId] ?? const [];
    for (final prereqId in prereqs) {
      if (colors[prereqId] == NodeColor.gray) {
        return true; // Cycle detected!
      }
      if (colors[prereqId] == NodeColor.white) {
        if (dfs(prereqId)) return true;
      }
    }
    
    colors[nodeId] = NodeColor.black;
    return false;
  }

  for (final node in nodes) {
    if (colors[node.id] == NodeColor.white) {
      if (dfs(node.id)) return true;
    }
  }
  return false;
}
```

---

#### B. Deterministic Pacing System

The pacing algorithm computes scheduling metrics without querying an LLM, making it fast and fully deterministic.

##### 1. Inputs
*   $N$: Set of nodes in the roadmap.
*   $E_i$: Base effort in hours for node $i \in N$ (default to `baseEffortHours` from node expansion or default duration, e.g. 10 hours).
*   $H_w$: Available hours per week ($H_w > 0$).
*   $T_{start}$: Date when the roadmap starts.
*   $T_{deadline}$: Optional target deadline date.

##### 2. Step-by-Step Scheduling Algorithm

###### Step 2.1: Topological Sort
Sort the nodes $N$ topologically to obtain an ordered list $v_1, v_2, \dots, v_n$ matching the dependency graph $G = (V, E)$.

###### Step 2.2: Nominal Pass (Critical Path Method in Hours)
We calculate the earliest start and end offsets in hours along the dependency paths:
*   For each node $i$ (in topological order):
    *   If $\text{prerequisites}(i)$ is empty:
        $$ES_i = 0\text{ hours}$$
    *   Else:
        $$ES_i = \max_{p \in \text{prerequisites}(i)} (EF_p)$$
    *   Earliest finish hours:
        $$EF_i = ES_i + E_i$$
*   The total critical path effort is:
    $$E_{critical} = \max_{i \in N} (EF_i)\text{ hours}$$

###### Step 2.3: Handle the Optional Deadline
Calculate the target duration in weeks:
$$W_{avail} = \frac{T_{deadline} - T_{start}}{\text{7 days}}$$

Compare the minimum weeks required at nominal study speed:
$$W_{critical\_req} = \frac{E_{critical}}{H_w}$$

We define the pacing adjustment factor $\alpha$:
*   If $T_{deadline}$ is not provided, $\alpha = 1.0$.
*   Otherwise, $\alpha = \frac{W_{avail}}{W_{critical\_req}}$.

###### Step 2.4: Compress or Decompress Schedule
*   **Case 1: No Target Deadline or Balanced Timeline ($\alpha = 1.0$)**
    *   Each node $i$ is scheduled with its nominal duration:
        $$W_i' = \frac{E_i}{H_w}\text{ weeks}$$
    *   Required weekly intensity: $H_{w, i}' = H_w$ hours/week.
*   **Case 2: Congested Timeline ($\alpha < 1.0$)**
    *   The user's deadline is too tight. We compress node durations to fit:
        $$W_i' = \frac{E_i}{H_w} \times \alpha\text{ weeks}$$
    *   Required weekly intensity increases:
        $$H_{w, i}' = \frac{H_w}{\alpha}\text{ hours/week}$$
    *   Nodes on the critical path are flagged as "High Intensity" in the UI.
*   **Case 3: Comfortable Timeline ($\alpha > 1.0$)**
    *   *Option A (Early Finish)*: Keep nominal pacing ($W_i' = E_i / H_w$) and finish early.
    *   *Option B (Timeline Distribution)*: Decompress node durations to spread the load evenly over the target period:
        $$W_i' = \frac{E_i}{H_w} \times \alpha\text{ weeks}$$
    *   Required weekly intensity decreases:
        $$H_{w, i}' = \frac{H_w}{\alpha}\text{ hours/week}$$

###### Step 2.5: Compute Node-Specific Calendars
We map the adjusted durations back into topological calendar start/end week offsets:
*   For each node $i$ (in topological order):
    *   If $\text{prerequisites}(i)$ is empty:
        $$StartWeek_i' = 0$$
    *   Else:
        $$StartWeek_i' = \max_{p \in \text{prerequisites}(i)} (EndWeek_p')$$
    *   $$EndWeek_i' = StartWeek_i' + W_i'$$

---

## 5. Verification Method

To independently verify the validity of these designs:
1.  **Test Execution**: Inspect the reliability and schema validation mock tests by reading:
    `app/test/features/career_path/ai_reliability_test.dart`.
2.  **Schema Check**: Validate the JSON schema above against standard JSON Schema validation tools (such as AJV).
3.  **State Machine Walkthrough**: Walk through the state transitions with a dry-run implementation using the Dart unit test files.
