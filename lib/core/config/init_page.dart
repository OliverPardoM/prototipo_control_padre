import 'package:control_parental/features/auth/domain/provider/auth_provider.dart';
import 'package:control_parental/features/profile/domain/provider/child_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class InitPage extends StatefulWidget {
  const InitPage({super.key});

  @override
  State<InitPage> createState() => _InitPageState();
}

class _InitPageState extends State<InitPage> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final auth = context.read<AuthProvider>();
    final child = context.read<ChildProvider>();

    await auth.loadUser();
    await child.loadChildren();

    if (!auth.isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    if (!child.hasChildren) {
      Navigator.pushReplacementNamed(context, '/setup-first-child');
      return;
    }

    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
