import 'models.dart';

class AstVerifier {
  /// Verifies that the [node] declared in metadata corresponds to a real class,
  /// abstract class, enum, mixin, extension, or typedef in [fileContent].
  ///
  /// Appends a [ValidationError] to [errors] if the node name is not declared in code.
  static void verifyNodeDeclaration(
    RepoNode node,
    String fileContent,
    List<ValidationError> errors,
  ) {
    final name = node.name;
    // Regex matching class, abstract class, enum, mixin, extension, or typedef
    final declarationRegExp = RegExp(
      r'\b(class|abstract\s+class|enum|mixin|extension|typedef)\s+' +
          RegExp.escape(name) +
          r'\b',
    );

    if (!declarationRegExp.hasMatch(fileContent)) {
      errors.add(ValidationError(
        'Metadata node "$name" does not correspond to a valid declaration (class/interface/enum/mixin) in the source code.',
        node.sourceFile,
      ));
    }
  }
}
