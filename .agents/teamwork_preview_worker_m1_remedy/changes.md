# Summary of Changes for Milestone 1 Remediation

## 1. DAG Validation Utilities Created
- **File**: `D:\Projects\CCAI\app\lib\features\skill_builder\domain\utils\dag_utils.dart`
- **Implementation**:
  - `hasCycle(Map<String, SkillNode> nodes)`: Uses Depth-First Search with 3-state tracking (`visiting`, `visited`, `unvisited`) to detect circular dependencies (including self-cycles, multi-node loops, and disconnected cyclic subgraphs) without throwing exceptions on orphan prerequisite IDs.
  - `getTopologicalSort(Map<String, SkillNode> nodes)`: Implements Kahn's algorithm (in-degree reduction with deterministic tie-breaking by node ID sorting) to compute valid prerequisite learning order. Throws `StateError` if a cycle is detected.
  - `validateAcyclic(Map<String, SkillNode> nodes)`: Returns `true` if graph is acyclic (`!hasCycle(nodes)`).
  - `getOrphanPrerequisiteIds(Map<String, SkillNode> nodes)`: Traverses node prerequisites and returns a deduplicated, sorted list of referenced prerequisite IDs missing from `nodes`.
  - Exposed both static methods on `abstract class DagUtils` and top-level functions for flexibility.

## 2. Comprehensive Unit Test Suite Added
- **File**: `D:\Projects\CCAI\app\test\features\skill_builder\domain\utils\dag_utils_test.dart`
- **Coverage**:
  - `hasCycle`: Empty maps, isolated nodes, linear chains (A->B->C), diamond DAGs, self-references (A->A), 2-node cycles (A<->B), 3-node cycles (A->B->C->A), disconnected cyclic subgraphs, graphs with orphan prerequisites.
  - `getTopologicalSort`: Empty maps, single nodes, linear chains, diamond DAGs, deterministic alphabetical sorting for tied in-degrees, `StateError` on cycles, orphan prerequisite tolerance.
  - `validateAcyclic`: Valid DAGs vs cyclic graphs.
  - `getOrphanPrerequisiteIds`: Empty maps, complete graphs, missing prerequisites deduplication and sorting.
  - `SkillResource` and `SkillQuizQuestion` serialization: `.toJson()` returning `Map<String, dynamic>`, `.toJsonString()` returning `String`, `fromJson` handling both `String` and `Map<String, dynamic>`.

## 3. Standardized Serialization in Domain Models
- **Files**:
  - `D:\Projects\CCAI\app\lib\features\skill_builder\domain\entities\skill_resource.dart`
  - `D:\Projects\CCAI\app\lib\features\skill_builder\domain\entities\skill_quiz_question.dart`
- **Changes**:
  - Explicitly typed `Map<String, dynamic> toJson() => toMap();`
  - Added `String toJsonString() => json.encode(toMap());`
  - Updated `fromJson(dynamic source)` factory constructors to handle both `Map<String, dynamic>` and `String` inputs seamlessly.
