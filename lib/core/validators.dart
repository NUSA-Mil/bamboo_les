typedef Validator = String? Function(String?);

class V {
  /// Обязательное поле
  static Validator required([String message = 'Поле обязательно для заполнения']) {
    return (value) => (value == null || value.trim().isEmpty) ? message : null;
  }

  /// Ограничение длины строки
  static Validator length({int min = 0, int max = 255}) {
    return (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return null; // проверку на пустоту делает V.required()
      if (text.length < min) return 'Не короче $min символов';
      if (text.length > max) return 'Не длиннее $max символов';
      return null;
    };
  }

  /// Целое число в заданном диапазоне
  static Validator integer({int? min, int? max, String? message}) {
    return (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return null;
      final n = int.tryParse(text);
      if (n == null) return message ?? 'Введите целое число';
      if (min != null && n < min) return 'Значение не меньше $min';
      if (max != null && n > max) return 'Значение не больше $max';
      return null;
    };
  }

  /// Положительное дробное число (для граммовки/количества ингредиентов)
  static Validator positiveDouble({double min = 0.01, double? max}) {
    return (value) {
      final text = (value?.trim() ?? '').replaceAll(',', '.');
      if (text.isEmpty) return null;
      final n = double.tryParse(text);
      if (n == null || !n.isFinite) return 'Введите корректное число';
      if (n < min) return 'Значение должно быть больше $min';
      if (max != null && n > max) return 'Значение не больше $max';
      return null;
    };
  }

  /// Адрес электронной почты
  static Validator email() {
    final re = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]{2,}$');
    return (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return null;
      return re.hasMatch(text) ? null : 'Некорректный адрес электронной почты';
    };
  }

  /// Телефонный номер (от 10 до 18 допустимых символов)
  static Validator phone() {
    final re = RegExp(r'^\+?[\d\s\-\(\)]{10,18}$');
    return (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return null;
      return re.hasMatch(text) ? null : 'Введите корректный номер телефона';
    };
  }

  /// Формат клубной карты: BF-XXXX (например, BF-1001)
  static Validator clubCardNumber() {
    final re = RegExp(r'^BF-\d{4,6}$');
    return (value) {
      final text = value?.trim().toUpperCase() ?? '';
      if (text.isEmpty) return null;
      return re.hasMatch(text)
          ? null
          : 'Формат номера карты: BF-XXXX (например, BF-1009)';
    };
  }

  /// Формат артикула блюда: XX-000 (например, DB-001)
  static Validator articleCode() {
    final re = RegExp(r'^[A-Z]{2,4}-\d{3,4}$');
    return (value) {
      final text = value?.trim().toUpperCase() ?? '';
      if (text.isEmpty) return null;
      return re.hasMatch(text)
          ? null
          : 'Формат артикула: XX-000 (например, DB-005)';
    };
  }

  /// Объединение нескольких проверок: возвращается первая сработавшая
  static Validator combine(List<Validator> validators) {
    return (value) {
      for (final v in validators) {
        final error = v(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}