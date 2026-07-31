import 'package:get/get.dart';

import '../controller/jobportal.controller.dart';

/// O módulo tem um único controller compartilhado por todas as suas telas
/// (hub, vagas, perfil, candidaturas, etc). Como essas telas são rotas
/// independentes no GetX, usamos `fenix: true` para que o controller seja
/// recriado automaticamente caso seja descartado ao sair de todas as rotas
/// do módulo, em vez de lançar "Controller not found" ao reentrar.
class JobPortalBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobPortalController>(() => JobPortalController(), fenix: true);
  }
}
