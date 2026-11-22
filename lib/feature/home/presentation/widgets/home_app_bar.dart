import 'package:agora_app/feature/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment:  MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Chats",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 34,
              color: color.onPrimaryContainer,
            ),
          ),

          CircleAvatar(
            radius: 25,
            backgroundColor: color.primary,
            child: IconButton(onPressed: () {

              context.read<AuthCubit>().logout() ;
            }, icon: Icon(Icons.search , color: Colors.white,)),
          ),
        ],
      ),
    );
  }
}
