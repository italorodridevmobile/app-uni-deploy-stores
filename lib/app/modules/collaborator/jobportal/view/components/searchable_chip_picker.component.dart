import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/inputs/input_app.component.dart';
import '../../../../utils/components/text_app.component.dart';
import 'skill_chip.component.dart';

/// Seletor de opções em chips para catálogos grandes: selecionados sempre
/// visíveis no topo, busca (sem distinção de caixa/acentos) e lista
/// recolhida com "Ver mais".
class SearchableChipPickerComponent extends StatefulWidget {
  final List<String> options;
  final List<String> selected;
  final ValueChanged<String> onToggle;
  final String searchHint;

  const SearchableChipPickerComponent({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
    this.searchHint = 'Buscar...',
  });

  @override
  State<SearchableChipPickerComponent> createState() =>
      _SearchableChipPickerComponentState();
}

class _SearchableChipPickerComponentState
    extends State<SearchableChipPickerComponent> {
  static const int _collapsedLimit = 12;
  static const int _searchLimit = 20;

  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  bool _expanded = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static String _normalize(String value) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    final lower = value.toLowerCase().trim();
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final char = String.fromCharCode(rune);
      final index = from.indexOf(char);
      buffer.write(index >= 0 ? to[index] : char);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final selectedKeys = widget.selected.map(_normalize).toSet();
    final query = _normalize(_query);

    final available = widget.options
        .where((o) => !selectedKeys.contains(_normalize(o)))
        .where((o) => query.isEmpty || _normalize(o).contains(query))
        .toList();

    final limit = _expanded
        ? available.length
        : (query.isEmpty ? _collapsedLimit : _searchLimit);
    final visible = available.take(limit).toList();
    final hidden = available.length - visible.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.selected.isNotEmpty) ...[
          TextAppComponent(
            value: 'Selecionados (${widget.selected.length})',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColor.neutral1,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.selected
                .map(
                  (item) => SkillChipComponent(
                    label: item,
                    selected: true,
                    onTap: () => widget.onToggle(item),
                    onRemove: () => widget.onToggle(item),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
        ],
        InputTextAppComponent(
          hintText: widget.searchHint,
          textEditingController: _searchCtrl,
          prefixIconData: Icons.search,
          accentColor: AppColor.pantone348C,
          showConfirmation: false,
          showError: false,
          showLabelAboveTextField: false,
          verticalPadding: 10,
          onChanged: (value) => setState(() {
            _query = value;
            _expanded = false;
          }),
        ),
        const SizedBox(height: 12),
        if (available.isEmpty)
          TextAppComponent(
            value: query.isEmpty
                ? 'Nenhuma outra opção disponível.'
                : 'Nenhum resultado para "${_query.trim()}".',
            fontSize: 12,
            color: AppColor.neutral1,
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: visible
                .map(
                  (item) => SkillChipComponent(
                    label: item,
                    onTap: () => widget.onToggle(item),
                  ),
                )
                .toList(),
          ),
        if (hidden > 0 || (_expanded && available.length > _collapsedLimit))
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _expanded = !_expanded),
              child: TextAppComponent(
                value: _expanded ? 'Ver menos' : 'Ver mais ($hidden)',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColor.pantone348C,
              ),
            ),
          ),
      ],
    );
  }
}
