import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart.dart';
import '../widgets/cart_body.dart';
import 'cart_cubit.dart';

class CubitCartPage extends StatelessWidget {
  const CubitCartPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => CartCubit(),
        child: Scaffold(
          appBar: AppBar(title: const Text('Cart · Cubit')),
          body: BlocBuilder<CartCubit, List<CartLine>>(
            builder: (context, lines) => CartBody(
              lines: lines,
              onAdd: context.read<CartCubit>().add,
              onQtyChanged: context.read<CartCubit>().changeQty,
            ),
          ),
        ),
      );
}