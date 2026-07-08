import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class TextRecognizerVerify {
  static final TextRecognizer _recognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  static CertificateResult validateCertificate(String text) {
    final normalized = _normalize(text);

    const certificateKeywords = [
      'unimed',
      'certificado',
      'certificate',
      'declaracao',
      'declaração',
      'conclusao',
      'conclusão',
      'participacao',
      'participação',
      'aprovacao',
      'aprovação',
    ];

    final hasCertificateIndicator = certificateKeywords.any(
      (keyword) => normalized.contains(_normalize(keyword)),
    );

    if (!hasCertificateIndicator) {
      return CertificateResult(
        valid: false,
        hearts: 0,
        category: 'Documento não identificado',
      );
    }

    const higherEducationKeywords = [
      'ensino superior',
      'graduacao',
      'graduação',
      'bacharelado',
      'licenciatura',
      'curso tecnico',
      'curso técnico',
      'pos graduacao',
      'pós-graduação',
      'especializacao',
      'especialização',
      'mestrado',
      'doutorado',
    ];

    final isHigherEducation = higherEducationKeywords.any((keyword) {
      final normalizedKeyword = _normalize(keyword);

      return RegExp(
        r'\b' + RegExp.escape(normalizedKeyword) + r'\b',
      ).hasMatch(normalized);
    });

    if (isHigherEducation) {
      return CertificateResult(
        valid: true,
        hearts: 160,
        category: 'Ensino Superior/Técnico/Pós',
      );
    }

    final hourPatterns = [
      RegExp(
        r'(?:carga\s*horaria[:\s]*)?(\d+)\s*(?:horas?|h)\b',
        caseSensitive: false,
      ),
      RegExp(
        r'carga\s*horaria[:\s]*(\d+)',
        caseSensitive: false,
      ),
    ];

    int? hours;

    for (final pattern in hourPatterns) {
      final match = pattern.firstMatch(normalized);

      if (match != null) {
        hours = int.tryParse(match.group(1)!);
        if (hours != null) {
          break;
        }
      }
    }

    if (hours != null && hours >= 2) {
      return CertificateResult(
        valid: true,
        hearts: 60,
        hours: hours,
        category: 'Curso/Treinamento',
      );
    }

    return CertificateResult(
      valid: false,
      hearts: 0,
      hours: hours,
      category: 'Inválido',
    );
  }

  static String _normalize(String text) {
    return text
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('à', 'a')
        .replaceAll('ã', 'a')
        .replaceAll('â', 'a')
        .replaceAll('é', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ô', 'o')
        .replaceAll('õ', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ç', 'c');
  }
}

class CertificateResult {
  final bool valid;
  final int hearts;
  final int? hours;
  final String category;

  CertificateResult({
    required this.valid,
    required this.hearts,
    this.hours,
    required this.category,
  });

  @override
  String toString() {
    return 'CertificateResult('
        'valid: $valid, '
        'hearts: $hearts, '
        'hours: $hours, '
        'category: $category'
        ')';
  }
}