import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wfh_attendance/blocs/login/login_bloc.dart';
import 'package:wfh_attendance/blocs/login/login_state.dart';
import 'package:wfh_attendance/blocs/signup/signup_bloc.dart';
import 'package:wfh_attendance/pages/home_screen.dart';
import 'package:wfh_attendance/pages/login_screen.dart';
import 'package:wfh_attendance/repositories/auth_repository.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: kIsWeb
          ? HydratedStorageDirectory.web
          : HydratedStorageDirectory((await getTemporaryDirectory()).path),
  );
  runApp(const AttendanceApp());
}

class AttendanceApp extends StatelessWidget {
  const AttendanceApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SignUpBloc(AuthRepository())),
        BlocProvider(create: (_) => LoginBloc(AuthRepository())),
      ],
      child: MaterialApp(
        title: 'Attendance App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFF2196F3),
          scaffoldBackgroundColor: const Color(0xFFF5F5F5),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2196F3),
            primary: const Color(0xFF2196F3),
          ),
          useMaterial3: true,
        ),
        home: Builder(builder: (context) => BlocBuilder<LoginBloc, LoginState>(builder: (context, state)=> state.user != null ? HomeScreen(token: state.user?.token ?? "") : const LoginScreen())) ,
      )
    );
  }
}







