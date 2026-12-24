import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/account.dart';
import '../models/operation.dart';

/// Переводы и значки для значений моделей. Сами модели об интерфейсе не знают.
extension AccountKindLabel on AccountKind {
  String label(AppLocalizations l10n) => switch (this) {
    AccountKind.card => l10n.kindCard,
    AccountKind.cash => l10n.kindCash,
    AccountKind.deposit => l10n.kindDeposit,
  };

  IconData get icon => switch (this) {
    AccountKind.card => Icons.credit_card,
    AccountKind.cash => Icons.payments_outlined,
    AccountKind.deposit => Icons.savings_outlined,
  };
}

extension AccountLabel on Account {
  String title(AppLocalizations l10n) => name.isEmpty ? kind.label(l10n) : name;
}

extension OperationTypeLabel on OperationType {
  String label(AppLocalizations l10n) => switch (this) {
    OperationType.expense => l10n.typeExpense,
    OperationType.income => l10n.typeIncome,
    OperationType.transfer => l10n.typeTransfer,
  };

  String filterLabel(AppLocalizations l10n) => switch (this) {
    OperationType.expense => l10n.filterExpense,
    OperationType.income => l10n.filterIncome,
    OperationType.transfer => l10n.filterTransfer,
  };
}

extension OperationCategoryLabel on OperationCategory {
  String label(AppLocalizations l10n) => switch (this) {
    OperationCategory.groceries => l10n.catGroceries,
    OperationCategory.transport => l10n.catTransport,
    OperationCategory.cafe => l10n.catCafe,
    OperationCategory.utilities => l10n.catUtilities,
    OperationCategory.health => l10n.catHealth,
    OperationCategory.mobile => l10n.catMobile,
    OperationCategory.study => l10n.catStudy,
    OperationCategory.other => l10n.catOther,
    OperationCategory.salary => l10n.catSalary,
    OperationCategory.scholarship => l10n.catScholarship,
    OperationCategory.gifts => l10n.catGifts,
    OperationCategory.installments => l10n.catInstallments,
    OperationCategory.otherIncome => l10n.catOtherIncome,
  };

  IconData get icon => switch (this) {
    OperationCategory.groceries => Icons.shopping_basket_outlined,
    OperationCategory.transport => Icons.directions_bus,
    OperationCategory.cafe => Icons.restaurant,
    OperationCategory.utilities => Icons.receipt_long,
    OperationCategory.health => Icons.favorite_border,
    OperationCategory.mobile => Icons.wifi,
    OperationCategory.study => Icons.school_outlined,
    OperationCategory.other => Icons.more_horiz,
    OperationCategory.salary => Icons.work_outline,
    OperationCategory.scholarship => Icons.account_balance_outlined,
    OperationCategory.gifts => Icons.card_giftcard,
    OperationCategory.installments => Icons.credit_score,
    OperationCategory.otherIncome => Icons.add_circle_outline,
  };
}

extension OperationLabel on Operation {
  String title(AppLocalizations l10n) =>
      category?.label(l10n) ?? type.label(l10n);

  IconData get icon => category?.icon ?? Icons.swap_horiz;
}
