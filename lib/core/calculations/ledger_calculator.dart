class LedgerCalculator {
  static double receivable(
    List<double> amounts,
  ) {
    return amounts.fold(
      0,
      (sum, value) => sum + value,
    );
  }

  static double payable(
    List<double> amounts,
  ) {
    return amounts.fold(
      0,
      (sum, value) => sum + value,
    );
  }
}