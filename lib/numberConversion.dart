String convertNumberToWords(double amount) {
  if (amount == 0) return "Zero Rupees Only";

  final units = [
    "",
    "One",
    "Two",
    "Three",
    "Four",
    "Five",
    "Six",
    "Seven",
    "Eight",
    "Nine",
    "Ten",
    "Eleven",
    "Twelve",
    "Thirteen",
    "Fourteen",
    "Fifteen",
    "Sixteen",
    "Seventeen",
    "Eighteen",
    "Nineteen"
  ];
  final tens = [
    "",
    "",
    "Twenty",
    "Thirty",
    "Forty",
    "Fifty",
    "Sixty",
    "Seventy",
    "Eighty",
    "Ninety"
  ];

  String numToWords(int n) {
    if (n == 0) return "";
    if (n < 20) return units[n];
    if (n < 100) {
      return tens[n ~/ 10] + (n % 10 != 0 ? " ${units[n % 10]}" : "");
    }
    if (n < 1000) {
      return "${units[n ~/ 100]} Hundred" +
          (n % 100 != 0 ? " ${numToWords(n % 100)}" : "");
    }
    if (n < 100000) {
      return "${numToWords(n ~/ 1000)} Thousand" +
          (n % 1000 != 0 ? " ${numToWords(n % 1000)}" : "");
    }
    if (n < 10000000) {
      return "${numToWords(n ~/ 100000)} Lakh" +
          (n % 100000 != 0 ? " ${numToWords(n % 100000)}" : "");
    }
    return "${numToWords(n ~/ 10000000)} Crore" +
        (n % 10000000 != 0 ? " ${numToWords(n % 10000000)}" : "");
  }

  int rupees = amount.floor();
  int paise = ((amount - rupees) * 100).round();

  String rupeesPart = numToWords(rupees).trim();
  String paisePart = numToWords(paise).trim();

  if (paise > 0) {
    return "$rupeesPart Rupees and $paisePart Paise Only";
  } else {
    return "$rupeesPart Rupees Only";
  }
}
