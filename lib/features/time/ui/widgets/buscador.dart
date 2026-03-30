import 'package:control_parental/core/widgets/inputs/custom_input.dart';
import 'package:control_parental/features/time/ui/widgets/app_filter.dart';
import 'package:flutter/material.dart';

class AppsSearchAndFilter extends StatefulWidget {
  final Function(String search, String filter) onChanged;

  const AppsSearchAndFilter({super.key, required this.onChanged});

  @override
  State<AppsSearchAndFilter> createState() => _AppsSearchAndFilterState();
}

class _AppsSearchAndFilterState extends State<AppsSearchAndFilter> {
  final TextEditingController _searchController = TextEditingController();

  String _search = "";
  String _filter = "Todos";

  void _emitChange() {
    widget.onChanged(_search, _filter);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /// BUSCADOR
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: AppSearchInput(
            controller: _searchController,
            hintText: "Buscar aplicaciones...",
            onChanged: (value) {
              setState(() {
                _search = value;
              });
              _emitChange();
            },
            onClear: () {
              _searchController.clear();
              setState(() {
                _search = "";
              });
              _emitChange();
            },
          ),
        ),

        const SizedBox(height: 12),

        /// FILTROS
        AppsFilterTabs(
          onFilterChanged: (filter) {
            setState(() {
              _filter = filter;
            });
            _emitChange();
          },
        ),
      ],
    );
  }
}
