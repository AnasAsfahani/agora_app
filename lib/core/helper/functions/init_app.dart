import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../firebase_options.dart';
import '../../di/service_locator.dart';
import '../custom_bloc_observer.dart';
import 'package:firebase_auth/firebase_auth.dart';



Future<void> initApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ================= FIREBASE EMULATORS =================

  // const emulatorHost = '10.0.2.2';
  //
  // await FirebaseAuth.instance.useAuthEmulator(
  //   emulatorHost,
  //   9099,
  // );
  //
  // FirebaseFirestore.instance.useFirestoreEmulator(
  //   emulatorHost,
  //   8080,
  // );
  //
  // FirebaseFunctions.instance.useFunctionsEmulator(
  //   emulatorHost,
  //   5001,
  // );
  //
  // // ================= APP CONFIGURATION =================

  Bloc.observer = CustomBlocObserver();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
      statusBarColor: Colors.transparent,
    ),
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await setup();

  await dotenv.load(fileName: ".env");
}
