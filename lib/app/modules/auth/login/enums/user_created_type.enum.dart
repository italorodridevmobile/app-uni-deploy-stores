enum UserCreatedTypeEnum {
  COLABORADOR('COLABORADOR'),
  PJ('PJ');

  final String name;

  const UserCreatedTypeEnum(this.name);

  static UserCreatedTypeEnum fromName(String name) =>
      UserCreatedTypeEnum.values.firstWhere(
        (e) => e.name == name,
        orElse: () => UserCreatedTypeEnum.COLABORADOR,
      );
}