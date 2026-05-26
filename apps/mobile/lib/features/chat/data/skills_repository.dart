import 'package:cursimob/core/network/dio_client.dart';
import 'package:cursimob/core/result/app_error.dart';
import 'package:cursimob/core/result/result.dart';
import 'package:cursimob/features/chat/domain/composer_attachments.dart';

class SkillsRepository {
  SkillsRepository({required DioClient client}) : _client = client;

  final DioClient _client;

  Future<Result<List<ComposerSkill>>> listSkills() async {
    try {
      final skills = await _client.getJson(
        '/skills',
        parser: (json) => (json['items'] as List<dynamic>)
            .map(
              (item) => ComposerSkill(
                id: item['id'] as String,
                title: item['title'] as String,
                description: item['description'] as String,
                prompt: item['prompt'] as String,
              ),
            )
            .toList(),
      );
      return ok(skills);
    } on AppError catch (error) {
      return err(error);
    }
  }
}
