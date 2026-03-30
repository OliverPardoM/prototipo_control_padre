import 'package:control_parental/core/layout/page_with_tittle.dart';
import 'package:control_parental/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  const MainLayout({super.key, required this.child});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  final _tabRoutes = ['/home', '/filter', '/time', '/configuration'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final routeName = ModalRoute.of(context)?.settings.name ?? '/home';
    final index = _tabRoutes.indexOf(routeName);
    if (index != -1 && index != _currentIndex) {
      _currentIndex = index;
    }
  }

  void _onTap(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);

    Navigator.pushReplacementNamed(context, _tabRoutes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<CustomColors>()!;
    String title = "App";
    if (widget.child is PageWithTitle) {
      title = (widget.child as PageWithTitle).pageTitle;
    }

    return Scaffold(
      backgroundColor: customColors.background,
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Inicio"),
          BottomNavigationBarItem(icon: Icon(Icons.filter), label: "Filtros"),
          BottomNavigationBarItem(icon: Icon(Icons.timelapse), label: "Tiempo"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Ajustes"),
        ],
      ),
    );
  }
}
