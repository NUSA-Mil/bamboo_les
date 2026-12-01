/// Ошибка уникальности/валидации при сохранении, привязанная к полям формы
class FieldValidationException implements Exception {
  final Map<String, String> fieldErrors;

  const FieldValidationException(this.fieldErrors);

  @override
  String toString() => 'FieldValidationException: $fieldErrors';
}

/// Ошибка при попытке удалить запись, на которую ссылаются другие сущности
class EntityInUseException implements Exception {
  final String message;

  const EntityInUseException(this.message);

  @override
  String toString() => message;
}