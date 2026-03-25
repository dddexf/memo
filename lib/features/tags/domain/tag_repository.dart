import 'tag.dart';

abstract class TagRepository {
  Future<List<Tag>> listTags();
  Stream<List<Tag>> watchTags();
  Future<List<Tag>> listTagsForNote(String noteId);
  Future<List<String>> listTagIdsForNote(String noteId);
  Future<Tag> createTag(String name);
  Future<void> bindTagsToNote(String noteId, List<String> tagIds);
}
