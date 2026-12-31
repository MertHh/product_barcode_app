import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/product_database.dart';
import 'data/product_repository.dart';
import 'providers/product_provider.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await openAppDatabase();
  runApp(ProductApp(repository: ProductRepository(db)));
}

class ProductApp extends StatelessWidget {
  const ProductApp({super.key, required this.repository});
  final ProductRepository repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProductProvider(repository)..load(),
      child: MaterialApp(
        title: 'Store Products',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
