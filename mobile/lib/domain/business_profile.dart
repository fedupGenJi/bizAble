class BusinessProfile {
  const BusinessProfile({
    required this.name,
    required this.ownerName,
    this.currencySymbol = 'Rs',
  });

  final String name;
  final String ownerName;
  final String currencySymbol;
}
