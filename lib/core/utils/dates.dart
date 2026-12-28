/// Dia do vencimento dentro do mês: dia 31 em fevereiro vira o último dia.
DateTime dayInMonth(int year, int month, int day) {
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, day > lastDay ? lastDay : day);
}

/// Divide um valor em parcelas mensais. Trabalha em centavos para a soma bater
/// com o total, e respeita o fim do mês (31/01 -> 28/02).
List<({double amount, DateTime date})> buildInstallments(
  double total,
  int count,
  DateTime first,
) {
  final cents = (total * 100).round();
  final base = cents ~/ count;
  final remainder = cents - base * count;
  return [
    for (var i = 0; i < count; i++)
      (
        amount: (base + (i < remainder ? 1 : 0)) / 100,
        date: dayInMonth(first.year, first.month + i, first.day),
      ),
  ];
}
