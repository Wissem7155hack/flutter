// Test simple, sans réseau : vérifie la conversion entre Dart et Supabase.
import 'package:flutter_test/flutter_test.dart';
import 'package:flt11_shopping_list/main.dart';

void main() {
  test('ShoppingItem.fromMap lit une ligne Supabase', () {
    final item = ShoppingItem.fromMap({
      'id': 7,
      'name': 'Lait',
      'category': 'Alimentaire',
      'quantity': 2,
      'is_bought': true,
    });

    expect(item.id, 7);
    expect(item.name, 'Lait');
    expect(item.category, 'Alimentaire');
    expect(item.quantity, 2);
    expect(item.isBought, true);
  });

  test('ShoppingItem.toInsert ne met pas id', () {
    final item = ShoppingItem(
      name: 'Pain',
      category: 'Autre',
      quantity: 3,
    );

    final map = item.toInsert();

    expect(map.containsKey('id'), false);
    expect(map['name'], 'Pain');
    expect(map['category'], 'Autre');
    expect(map['quantity'], 3);
    expect(map['is_bought'], false);
  });
}
