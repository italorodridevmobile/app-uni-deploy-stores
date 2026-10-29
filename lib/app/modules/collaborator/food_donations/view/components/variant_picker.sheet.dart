import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/collaborator/food_donation.model.dart';
import '../../../../utils/components/text_app.component.dart';
import 'food_donation_format.dart';

/// Escolha manual do produto entre os aceitos na campanha, com busca por nome,
/// marca ou alimento. Fecha devolvendo o produto escolhido.
class VariantPickerSheet extends StatefulWidget {
  final List<FoodVariantModel> variants;

  const VariantPickerSheet({super.key, required this.variants});

  static Future<FoodVariantModel?> show(
    BuildContext context,
    List<FoodVariantModel> variants,
  ) {
    return showModalBottomSheet<FoodVariantModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VariantPickerSheet(variants: variants),
    );
  }

  @override
  State<VariantPickerSheet> createState() => _VariantPickerSheetState();
}

class _VariantPickerSheetState extends State<VariantPickerSheet> {
  String _search = '';

  List<FoodVariantModel> get _filtered {
    final term = _search.trim().toLowerCase();
    if (term.isEmpty) return widget.variants;
    return widget.variants
        .where(
          (v) => [
            v.name,
            v.brand,
            v.foodItemName,
          ].any((e) => e != null && e.toLowerCase().contains(term)),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Buscar produto',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) => setState(() => _search = value),
                  ),
                ),
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: TextAppComponent(
                            value: 'Nenhum produto encontrado.',
                            color: AppColor.neutral1,
                          ),
                        )
                      : ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final v = items[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                v.displayName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.pantone7722C,
                                ),
                              ),
                              subtitle: Text(
                                [
                                  v.foodItemName,
                                  FoodDonationFormat.quantity(
                                    v.quantityPerPackage,
                                    v.itemUnitLabel,
                                  ),
                                ].where((e) => e != null && e.isNotEmpty).join(
                                  ' · ',
                                ),
                              ),
                              trailing: const Icon(
                                Icons.add_circle_outline,
                                color: AppColor.pantone348C,
                              ),
                              onTap: () => Navigator.of(context).pop(v),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
