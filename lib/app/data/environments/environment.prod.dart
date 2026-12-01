abstract class EnvironmentProd {
  static const URL_DNS =
      'https://backend-appcolabora.unimedjp.com.br/app-colabora';

  // O App ID do OneSignal é público por natureza (vai no SDK).
  // NUNCA coloque a REST API Key aqui: ela dá acesso administrativo ao app
  // OneSignal e qualquer string do binário pode ser extraída.
  static const APP_ID_ONE_SIGNAL = 'c388ace5-98b2-4e79-9816-c0b355859068';
}
