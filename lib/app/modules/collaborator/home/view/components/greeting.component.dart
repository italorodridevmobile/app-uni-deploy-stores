import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';

import '../../../../../data/models/collaborator/profile.model.dart';
import '../../../../../services/profile.service.dart';

class GreetingComponent extends StatefulWidget {
  final ProfileService profileService;
  final ProfileModel data;

  const GreetingComponent({
    super.key,
    required this.data,
    required this.profileService,
  });

  @override
  State<GreetingComponent> createState() => _GreetingComponentState();
}

class _GreetingComponentState extends State<GreetingComponent> {
  String _currentText = '';
  bool _newLabel = false;

  @override
  void initState() {
    super.initState();

    // só roda a saudação se ainda não mostrou
    if (!widget.profileService.showGreeting.value) {
      _prepareGreeting();

      // depois de 5 segundos troca para o nome
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _newLabel = true;
            widget.profileService.showGreeting.value = true;
          });
        }
      });
    }
  }

  void _prepareGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 6 && hour < 12) {
      _currentText = "Bom dia!";
    } else if (hour >= 12 && hour < 18) {
      _currentText = "Boa tarde!";
    } else if (hour >= 18 && hour < 24) {
      _currentText = "Boa noite!";
    } else {
      _currentText = "Boa madrugada!";
    }
  }

  @override
  Widget build(BuildContext context) {
    // Se já mostrou antes, retorna só o nome direto
    if (widget.profileService.showGreeting.value) {
      return widget.data.nomeUsuario != null
          ? Row(
              children: [
                TextComponent(
                  value: 'Olá, ',
                  fontSize: 18,
                  color: Colors.white,
                ),
                TextComponent(
                  value: widget.data.nomeUsuario.toString(),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ],
            )
          : Container();
    }

    // Caso contrário, mostra animação
    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(seconds: 3),
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: _newLabel
            ? Text(
                widget.data.nomeUsuario ?? 'Olá',
                key: const ValueKey('nova'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              )
            : Text(
                _currentText,
                key: const ValueKey('saudacao'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
