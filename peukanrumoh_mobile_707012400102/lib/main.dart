import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/app_theme.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/auth_state.dart';
import 'cubits/product_cubit.dart';
import 'cubits/product_state.dart';
import 'cubits/review_cubit.dart';
import 'cubits/review_state.dart';
import 'pages/home_page.dart';
import 'services/api_service.dart';
import 'utils/helpers.dart';

void main() {
  runApp(MyApp(api: ApiService()));
}

class MyApp extends StatelessWidget {
  final ApiService api;

  const MyApp({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // ..checkLogin() langsung dipanggil saat Cubit dibuat
        BlocProvider(create: (_) => AuthCubit(api)..checkLogin()),
        BlocProvider(create: (_) => ProductCubit(api)..loadProducts()),
        BlocProvider(create: (_) => ReviewCubit(api)),
      ],
      // Pesan dari ketiga Cubit ditampilkan sebagai SnackBar
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthCubit, AuthState>(
            listenWhen: (previous, current) => current.message != null,
            listener: (context, state) {
              showMessage(state.message!, isError: state.isError);
            },
          ),
          BlocListener<ProductCubit, ProductState>(
            listenWhen: (previous, current) => current.message != null,
            listener: (context, state) {
              showMessage(state.message!, isError: state.isError);
            },
          ),
          BlocListener<ReviewCubit, ReviewState>(
            listenWhen: (previous, current) => current.message != null,
            listener: (context, state) {
              showMessage(state.message!, isError: state.isError);
            },
          ),
        ],
        child: MaterialApp(
          title: 'Peukan Rumoh',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: messengerKey,
          theme: AppTheme.light,
          home: const HomePage(),
        ),
      ),
    );
  }
}
