class AppValidator {
  AppValidator._();

  static String? validateEmptyField(String? value, String fieldName) {
    if(value == null || value.isEmpty){
     return "Please enter $fieldName";
    }
    return null;
  }
}
