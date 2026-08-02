class PortfolioCalculator {
  static double portfolioValue(
    List<double> values,
  ) {
    return values.fold(
      0,
      (sum, value) => sum + value,
    );
  }
}