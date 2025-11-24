import 'package:flutter/material.dart';

class CartModel extends ChangeNotifier{
  // list of items on sale
  final List _shopItems = [
    //[itemsNames, itemsPrice,imagePath, color],
    ['Avocado', '4.00','assets/images/image1.png', Colors.green,],
    ['Banana', '2.50','assets/images/image2.png', Colors.yellow],
    ['Tea', '3.50','assets/images/image3.png', Colors.brown],
    ['Chicken', '12.00','assets/images/image4.png', Colors.red],
  ];
  get shopItems=> _shopItems;

  // list of cart items
  final List _cartItems = [];

  get cartItems => _cartItems;


  // add cartItems
  void addItemsToCart (int index) {
    _cartItems.add(_shopItems[index]);
    notifyListeners();
  }

  // remove items from cart
 void removeItemFromCart (int index) {
    _cartItems.removeAt(index);
    notifyListeners();
 }

 // Calculate total price
  String calculateTotal() {
    double totalPrice = 0;
    for (int i = 0; i < _cartItems.length; i++) {
      totalPrice += double.parse(_cartItems[i][1]);
    }
    return totalPrice.toStringAsFixed(2);
  }

}