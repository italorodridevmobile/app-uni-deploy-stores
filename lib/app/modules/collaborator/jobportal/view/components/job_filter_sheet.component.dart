import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../utils/components/button_app.component.dart';
import '../../../../utils/components/select_component_app.component.dart';
import '../../../../utils/components/switch_app.component.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../controller/jobportal.controller.dart';
import '../../enums/job_modality.enum.dart';
import '../../enums/job_type.enum.dart';

class JobFilterSheetComponent extends StatefulWidget {
  final JobPortalController controller;

  const JobFilterSheetComponent({super.key, required this.controller});

  @override
  State<JobFilterSheetComponent> createState() => _JobFilterSheetComponentState();
}

class _JobFilterSheetComponentState extends State<JobFilterSheetComponent> {
  late String? area;
  late String? setor;
  late String? unidade;
  late JobModalityEnum? modalidade;
  late JobTypeEnum? tipo;
  late bool onlyCompatible;

  @override
  void initState() {
    super.initState();
    area = widget.controller.filterArea.value;
    setor = widget.controller.filterSetor.value;
    unidade = widget.controller.filterUnidade.value;
    modalidade = widget.controller.filterModalidade.value;
    tipo = widget.controller.filterTipo.value;
    onlyCompatible = widget.controller.onlyCompatible.value;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextAppComponent(
            value: 'Filtrar vagas',
            fontSize: 18,
            fontWeight: FontWeight.w800,
            fontFamily: AppFont.UnimedSlab,
            color: AppColor.pantone348C,
          ),
          const SizedBox(height: 16),
          SelectAppComponent(
            primaryColor: AppColor.pantone348C,
            labelText: 'Área',
            initialValue: area,
            menuItemData: [
              const MenuItemData(label: 'Todas as áreas', value: null),
              ...widget.controller.availableAreas.map(
                (e) => MenuItemData(label: e, value: e),
              ),
            ],
            onChanged: (val) => setState(() => area = val),
          ),
          const SizedBox(height: 12),
          SelectAppComponent(
            primaryColor: AppColor.pantone348C,
            labelText: 'Setor',
            initialValue: setor,
            menuItemData: [
              const MenuItemData(label: 'Todos os setores', value: null),
              ...widget.controller.availableSetores.map(
                (e) => MenuItemData(label: e, value: e),
              ),
            ],
            onChanged: (val) => setState(() => setor = val),
          ),
          const SizedBox(height: 12),
          SelectAppComponent(
            primaryColor: AppColor.pantone348C,
            labelText: 'Unidade',
            initialValue: unidade,
            menuItemData: [
              const MenuItemData(label: 'Todas as unidades', value: null),
              ...widget.controller.availableUnidades.map(
                (e) => MenuItemData(label: e, value: e),
              ),
            ],
            onChanged: (val) => setState(() => unidade = val),
          ),
          const SizedBox(height: 12),
          SelectAppComponent(
            primaryColor: AppColor.pantone348C,
            labelText: 'Modalidade',
            initialValue: modalidade,
            menuItemData: [
              const MenuItemData(label: 'Todas as modalidades', value: null),
              ...JobModalityEnum.values.map(
                (e) => MenuItemData(label: e.label, value: e),
              ),
            ],
            onChanged: (val) => setState(() => modalidade = val),
          ),
          const SizedBox(height: 12),
          SelectAppComponent(
            primaryColor: AppColor.pantone348C,
            labelText: 'Tipo de vaga',
            initialValue: tipo,
            menuItemData: [
              const MenuItemData(label: 'Todos os tipos', value: null),
              ...JobTypeEnum.values.map(
                (e) => MenuItemData(label: e.label, value: e),
              ),
            ],
            onChanged: (val) => setState(() => tipo = val),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SwitchAppComponent(
                color: AppColor.pantone348C,
                initialValue: onlyCompatible,
                onChanged: (val) => setState(() => onlyCompatible = val),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextAppComponent(
                  value: 'Mostrar apenas vagas compatíveis comigo',
                  fontSize: 13,
                  color: AppColor.pantone7722C,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ButtonOutlineAppComponent(
                  label: 'Limpar filtros',
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  onPressed: () {
                    widget.controller.clearFilters();
                    Navigator.pop(context);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ButtonAppComponent(
                  label: 'Aplicar',
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  onPressed: () {
                    widget.controller.filterArea.value = area;
                    widget.controller.filterSetor.value = setor;
                    widget.controller.filterUnidade.value = unidade;
                    widget.controller.filterModalidade.value = modalidade;
                    widget.controller.filterTipo.value = tipo;
                    widget.controller.onlyCompatible.value = onlyCompatible;
                    widget.controller.applyFilters();
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 45),
        ],
      ),
    );
  }
}
