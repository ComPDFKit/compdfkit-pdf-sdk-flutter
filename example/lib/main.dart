// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.
// example/lib/main.dart

import 'package:flutter/material.dart';

import 'package:compdfkit_flutter_example/app/example_app.dart';
import 'package:compdfkit_flutter_example/app/global_initializer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlobalInitializer.instance.initialize();
  runApp(const MyApp());
}
