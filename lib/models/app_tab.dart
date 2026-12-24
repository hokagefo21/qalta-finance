/// Вкладки главного экрана. Имя вкладки можно передать в push-уведомлении:
/// данные `tab: goals` откроют «Цели».
enum AppTab {
  overview,
  operations,
  goals,
  profile;

  static AppTab fromName(Object? name) =>
      values.asNameMap()[name] ?? AppTab.overview;
}
