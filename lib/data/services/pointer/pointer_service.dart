import '../../../domain/models/pointer_button.dart';

abstract interface class PointerService {
  Future<void> moveBy(int deltaX, int deltaY);

  Future<void> click(PointerButton button);

  /// Turns the wheel, positive towards the bottom of the page.
  Future<void> scroll(int notches);
}
