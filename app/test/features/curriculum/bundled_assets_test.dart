import 'package:examen_app/features/curriculum/data/curriculum_loader.dart';
import 'package:examen_app/features/curriculum/domain/curriculum_module_spec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'modules are found in the app bundle through the asset manifest',
    () async {
      final ids = [
        for (final text in await bundledCurriculumModules())
          CurriculumModuleSpec.parse(text).id,
      ];
      expect(ids, unorderedEquals(['do', 'generic']));
    },
  );
}
