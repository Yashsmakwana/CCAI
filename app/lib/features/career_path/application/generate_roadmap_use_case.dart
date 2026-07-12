import '../domain/entities/career_dna.dart';
import '../domain/entities/roadmap.dart';
import '../domain/entities/roadmap_draft.dart';
import '../domain/entities/roadmap_node.dart';
import '../domain/entities/roadmap_stage.dart';
import '../domain/repositories/ai_coach_repository.dart';
import '../domain/repositories/storage_repository.dart';

class GenerateRoadmapUseCase {
  final AICoachRepository _aiCoachRepository;
  final StorageRepository _storageRepository;

  GenerateRoadmapUseCase(this._aiCoachRepository, this._storageRepository);

  Future<Roadmap> execute(CareerDNA dna) async {
    if (dna.targetRole.trim().isEmpty ||
        dna.currentProficiency.trim().isEmpty ||
        dna.backgroundSkills.isEmpty) {
      throw StateError('Career DNA needs a target role, proficiency, and skills.');
    }

    final draft = await _aiCoachRepository.generateRoadmapSkeleton(dna);
    final roadmap = _buildRoadmap(dna, draft);
    await _storageRepository.saveRoadmap(roadmap);
    return roadmap;
  }

  Roadmap _buildRoadmap(CareerDNA dna, RoadmapDraft draft) {
    _requireText(draft.title, 'Roadmap title', 80);
    _requireText(draft.summary, 'Roadmap summary', 320);
    _requireText(draft.estimatedDuration, 'Roadmap duration', 48);
    if (draft.stages.length < 2 || draft.stages.length > 4) {
      throw FormatException('A roadmap must contain 2 to 4 stages.');
    }

    final totalNodes = draft.stages.fold<int>(0, (total, stage) => total + stage.nodes.length);
    if (totalNodes < 4 || totalNodes > 18) {
      throw FormatException('A roadmap must contain 4 to 18 nodes.');
    }

    final roadmapId = 'roadmap-${DateTime.now().microsecondsSinceEpoch}';
    final nodeIdsByTitle = <String, String>{};
    final entries = <_NodeEntry>[];

    for (var stageIndex = 0; stageIndex < draft.stages.length; stageIndex++) {
      final stage = draft.stages[stageIndex];
      _requireText(stage.title, 'Stage title', 80);
      _requireText(stage.objective, 'Stage objective', 240);
      if (stage.nodes.isEmpty || stage.nodes.length > 6) {
        throw FormatException('Each stage must contain 1 to 6 nodes.');
      }

      for (var nodeIndex = 0; nodeIndex < stage.nodes.length; nodeIndex++) {
        final node = stage.nodes[nodeIndex];
        _validateNode(node);
        final key = _titleKey(node.title);
        if (nodeIdsByTitle.containsKey(key)) {
          throw FormatException('Node titles must be unique for prerequisites.');
        }
        final nodeId = '$roadmapId-stage-$stageIndex-node-$nodeIndex';
        nodeIdsByTitle[key] = nodeId;
        entries.add(_NodeEntry(stageIndex, node, nodeId));
      }
    }

    final prerequisites = <String, List<String>>{};
    for (final entry in entries) {
      final ids = <String>[];
      for (final reference in entry.draft.prerequisiteReferences) {
        final prerequisiteId = nodeIdsByTitle[_titleKey(reference)];
        if (prerequisiteId == null || prerequisiteId == entry.id) {
          throw FormatException('Each prerequisite must reference another roadmap node.');
        }
        if (!ids.contains(prerequisiteId)) ids.add(prerequisiteId);
      }
      prerequisites[entry.id] = ids;
    }
    _rejectCycles(prerequisites);

    final stages = <RoadmapStage>[];
    for (var stageIndex = 0; stageIndex < draft.stages.length; stageIndex++) {
      final stage = draft.stages[stageIndex];
      final stageId = '$roadmapId-stage-$stageIndex';
      final nodes = entries
          .where((entry) => entry.stageIndex == stageIndex)
          .map((entry) => RoadmapNode(
                id: entry.id,
                title: entry.draft.title.trim(),
                briefDescription: entry.draft.briefDescription.trim(),
                whyThisMatters: entry.draft.whyThisMatters.trim(),
                estimatedDuration: entry.draft.estimatedDuration.trim(),
                skillTags: entry.draft.skillTags.map((tag) => tag.trim()).toList(),
                prerequisiteIds: prerequisites[entry.id]!,
                isUnlocked: prerequisites[entry.id]!.isEmpty,
              ))
          .toList();
      stages.add(RoadmapStage(
        id: stageId,
        title: stage.title.trim(),
        objective: stage.objective.trim(),
        nodes: nodes,
      ));
    }

    return Roadmap(
      id: roadmapId,
      generatedForRole: dna.targetRole.trim(),
      title: draft.title.trim(),
      summary: draft.summary.trim(),
      estimatedDuration: draft.estimatedDuration.trim(),
      stages: stages,
    );
  }

  void _validateNode(RoadmapNodeDraft node) {
    _requireText(node.title, 'Node title', 80);
    _requireText(node.briefDescription, 'Node description', 240);
    _requireText(node.whyThisMatters, 'Node rationale', 240);
    _requireText(node.estimatedDuration, 'Node duration', 48);
    if (node.skillTags.length > 5 || node.prerequisiteReferences.length > 3) {
      throw FormatException('Nodes contain too many tags or prerequisites.');
    }
    for (final value in [...node.skillTags, ...node.prerequisiteReferences]) {
      _requireText(value, 'Node metadata', 80);
    }
  }

  void _requireText(String value, String field, int maxLength) {
    if (value.trim().isEmpty || value.trim().length > maxLength) {
      throw FormatException('$field is missing or too long.');
    }
  }

  String _titleKey(String title) => title.trim().toLowerCase();

  void _rejectCycles(Map<String, List<String>> prerequisites) {
    final visiting = <String>{};
    final visited = <String>{};

    void visit(String nodeId) {
      if (visited.contains(nodeId)) return;
      if (!visiting.add(nodeId)) {
        throw FormatException('Roadmap prerequisites contain a cycle.');
      }
      for (final prerequisite in prerequisites[nodeId]!) {
        visit(prerequisite);
      }
      visiting.remove(nodeId);
      visited.add(nodeId);
    }

    for (final nodeId in prerequisites.keys) {
      visit(nodeId);
    }
  }
}

class _NodeEntry {
  final int stageIndex;
  final RoadmapNodeDraft draft;
  final String id;

  const _NodeEntry(this.stageIndex, this.draft, this.id);
}
