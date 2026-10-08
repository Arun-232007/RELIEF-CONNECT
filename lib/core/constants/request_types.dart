// Must exactly match the category strings the backend expects
// (see app/utils/request_utils.py VALID_CATEGORIES on the backend).
class RequestTypes {
  static const String food = "food";
  static const String water = "water";
  static const String medicine = "medicine";
  static const String rescue = "rescue";
  static const String shelter = "shelter";
  static const String transport = "transport";

  static const List<String> all = [food, water, medicine, rescue, shelter, transport];
}
