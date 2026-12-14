import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart.dart';

class CartCubit extends Cubit<List<CartLine>> {
  CartCubit() : super(const []);

  void add(Product p) => emit(state.withProduct(p));
  void remove(String id) => emit(state.without(id));
  void changeQty(String id, int delta) => emit(state.changeQty(id, delta));
}