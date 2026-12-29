/// Códigos dos países aceitos no cadastro de WhatsApp.
const Map<String, String> countryDialCodes = {
  'BR': '+55',
  'US': '+1',
  'PT': '+351',
  'ES': '+34',
  'AR': '+54',
  'MX': '+52',
  'CA': '+1',
  'FR': '+33',
  'DE': '+49',
  'IT': '+39',
};

String _digits(String value) => value.replaceAll(RegExp(r'\D'), '');

String _dialDigits(String country) =>
    _digits(countryDialCodes[country] ?? countryDialCodes['BR']!);

/// Número como o banco guarda: código do país + número, só dígitos
/// (ex.: 5519997838974). É assim que o assistente reconhece quem escreveu.
///
/// Aceita quem já digitou o código do país. Devolve vazio se não houver número.
String fullPhone(String country, String input) {
  final digits = _digits(input);
  if (digits.isEmpty) return '';
  final code = _dialDigits(country);
  final hasCode = input.trim().startsWith('+') ||
      (country == 'BR' && digits.length >= 12 && digits.startsWith(code));
  return hasCode ? digits : '$code$digits';
}

/// Número sem o código do país, para exibir ao lado do seletor de país.
String localPhone(String country, String? stored) {
  final digits = _digits(stored ?? '');
  final code = _dialDigits(country);
  // No Brasil, "55" também é um DDD: só é código do país com 12 ou 13 dígitos.
  if (country == 'BR' && digits.length < 12) return digits;
  return digits.startsWith(code) ? digits.substring(code.length) : digits;
}

/// Confere o tamanho do número antes de salvar.
bool isValidPhone(String country, String input) {
  final length = fullPhone(country, input).length - _dialDigits(country).length;
  if (country == 'BR') return length == 10 || length == 11;
  return length >= 7 && length <= 13;
}
