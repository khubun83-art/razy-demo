import 'package:flutter_test/flutter_test.dart';
import 'package:razybot/data/blocks.dart';
import 'package:razybot/data/templates.dart';

void main() {
  test('several roles are all given', () {
    final role = botTemplates.firstWhere((t) => t.title == 'บอทรับยศ');
    final py = generatePython(role.build({TemplateField.role: 'a,b'}));
    expect('add_roles'.allMatches(py), hasLength(2));
    expect('remove_roles'.allMatches(py), hasLength(2));
    final panel = botTemplates.firstWhere(
      (t) => t.title.contains('person/dev'),
    );
    final code = generatePython(panel.build({TemplateField.role: 'a,b'}));
    expect(code, contains('["dev"] if self.kind == "dev" else ["a","b"]'));
  });
}
