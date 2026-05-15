import 'package:flutter/material.dart';

import './features/routes/route_generals.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Proyecto Reportaje UDLA',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      initialRoute: RouteGenerals.inicioSesion,
      routes: RouteGenerals.routes,
    );
  }
}
