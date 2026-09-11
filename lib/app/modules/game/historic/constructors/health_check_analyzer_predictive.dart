class HealthCheckAnalyzer {
  static const Map<String, int> _values = {
    "muito mal": -2,
    "mal": -1,
    "neutro": 0,
    "bem": 1,
    "muito bem": 2,
  };

  static String analyze(List<String> checkins) {
    if (checkins.isEmpty) return "Sem dados para análise";
    // Converter para números
    final scores = checkins.map((e) => _values[e.toLowerCase()] ?? 0).toList();

    // Média
    final avg = scores.reduce((a, b) => a + b) / scores.length;

    // Desvio (pra medir instabilidade)
    final variance =
        scores.map((s) => (s - avg) * (s - avg)).reduce((a, b) => a + b) /
        scores.length;
    final stdDev = variance.sqrt();

    // Classificação da média
    String feeling;
    if (avg <= -1) {
      feeling = "Mês ruim";
    } else if (avg < -0.5) {
      feeling = "Tendência negativa";
    } else if (avg <= 0.5) {
      feeling = "Neutro/estável";
    } else if (avg < 1) {
      feeling = "Tendência positiva";
    } else {
      feeling = "Mês muito bom";
    }

    // Ajustar se for instável
    if (stdDev! > 1.2) {
      feeling += " (instável)";
    }

    return "Resultado: $feeling\nMédia: ${avg.toStringAsFixed(2)}";
  }
}

extension on num {
  double? sqrt() => (this is int ? (this as int).toDouble() : this as double)
      .toDouble()
      .sqrtInternal();

  double? sqrtInternal() => this > 0 ? this.toDouble().sqrtNewton() : 0;

  double? sqrtNewton([double? guess]) {
    guess ??= this / 2;
    for (int i = 0; i < 10; i++) {
      guess = (guess! + this / guess) / 2;
    }
    return guess;
  }
}
