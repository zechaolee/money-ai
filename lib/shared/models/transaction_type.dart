enum TransactionType {
  expense,
  income;

  String get label {
    switch (this) {
      case TransactionType.expense:
        return '支出';
      case TransactionType.income:
        return '收入';
    }
  }

  String get dbValue {
    switch (this) {
      case TransactionType.expense:
        return 'expense';
      case TransactionType.income:
        return 'income';
    }
  }

  static TransactionType fromDb(String value) {
    switch (value) {
      case 'income':
        return TransactionType.income;
      default:
        return TransactionType.expense;
    }
  }
}
