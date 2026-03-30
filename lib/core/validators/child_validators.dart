class ChildValidators {
  static String? validateName(String? v) {
    if (v == null || v.trim().isEmpty) {
      return "El nombre es obligatorio";
    }

    if (v.length < 2) {
      return "El nombre es muy corto";
    }

    return null;
  }

  static String? validateAge(String? v) {
    if (v == null || v.isEmpty) {
      return "La edad es obligatoria";
    }

    final age = int.tryParse(v);

    if (age == null) {
      return "Edad inválida";
    }

    if (age < 3) {
      return "Edad mínima 3 años";
    }

    if (age > 17) {
      return "Edad máxima 17 años";
    }

    return null;
  }
}
