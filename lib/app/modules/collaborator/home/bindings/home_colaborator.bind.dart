import 'package:get/get.dart';

// HomeCollaboratorController é registrado como singleton permanente em
// InitStateService, pois é compartilhado entre a Home e a tela de Check-in
// (acessadas por fluxos de navegação distintos), evitando que o GetX o
// descarte ao sair de uma dessas rotas.
class HomeCollaboratorBinding implements Bindings {
  @override
  void dependencies() {}
}
