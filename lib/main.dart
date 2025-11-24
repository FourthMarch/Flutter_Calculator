import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    // Membungkus Root App dengan Provider agar bisa diakses di mana saja
    ChangeNotifierProvider(
      create: (context) => CalculatorLogic(),
      child: const MyApp(),
    ),
  );
}

// ---------------------------------------------------------
// 1. BAGIAN PROVIDER (Logic Global & Data Penting)
// ---------------------------------------------------------
class CalculatorLogic extends ChangeNotifier {
  String _display = '0';
  String get display => _display;

  // Variabel untuk menyimpan riwayat kecil di atas angka utama
  String _history = '';
  String get history => _history;

  // Menambah angka/operator
  void input(String value) {
    if (_display == '0' && !_isOperator(value)) {
      _display = value;
    } else {
      // Mencegah operator ganda berurutan (misal: ++ atau */)
      if (_isOperator(value) && _isOperator(_display[_display.length - 1])) {
        _display = _display.substring(0, _display.length - 1) + value;
      } else {
        _display += value;
      }
    }
    notifyListeners();
  }

  bool _isOperator(String char) {
    return ['+', '-', 'x', '/'].contains(char);
  }

  // Hapus semua
  void clear() {
    _display = '0';
    _history = '';
    notifyListeners();
  }

  // Hapus satu karakter (Backspace)
  void delete() {
    if (_display.length > 1) {
      _display = _display.substring(0, _display.length - 1);
    } else {
      _display = '0';
    }
    notifyListeners();
  }

  // LOGIKA PERHITUNGAN (Mendukung Order of Operations)
  void calculate() {
    try {
      _history = _display; // Simpan ekspresi lama ke history

      // 1. Parsing string menjadi List token (angka dan operator)
      List<String> tokens = _tokenize(_display);

      if (tokens.isEmpty) return;

      // 2. Prioritas 1: Perkalian (x) dan Pembagian (/)
      int i = 0;
      while (i < tokens.length) {
        if (tokens[i] == 'x' || tokens[i] == '/') {
          double left = double.parse(tokens[i - 1]);
          double right = double.parse(tokens[i + 1]);
          double res = 0;

          if (tokens[i] == 'x') res = left * right;
          if (tokens[i] == '/') {
            if (right == 0) throw Exception("Div0");
            res = left / right;
          }

          tokens[i - 1] = res.toString();
          tokens.removeAt(i);
          tokens.removeAt(i);

          i--;
        }
        i++;
      }

      // 3. Prioritas 2: Penjumlahan (+) dan Pengurangan (-)
      i = 0;
      while (i < tokens.length) {
        if (tokens[i] == '+' || tokens[i] == '-') {
          double left = double.parse(tokens[i - 1]);
          double right = double.parse(tokens[i + 1]);
          double res = 0;

          if (tokens[i] == '+') res = left + right;
          if (tokens[i] == '-') res = left - right;

          tokens[i - 1] = res.toString();
          tokens.removeAt(i);
          tokens.removeAt(i);
          i--;
        }
        i++;
      }

      double finalResult = double.parse(tokens[0]);

      if (finalResult == finalResult.roundToDouble()) {
        _display = finalResult.toInt().toString();
      } else {
        _display = finalResult.toString();
      }
    } catch (e) {
      _display = "Error";
    }
    notifyListeners();
  }

  // Helper untuk memecah string jadi token
  List<String> _tokenize(String expression) {
    List<String> tokens = [];
    String currentNumber = "";

    for (int i = 0; i < expression.length; i++) {
      String char = expression[i];
      if (_isOperator(char)) {
        if (currentNumber.isNotEmpty) {
          tokens.add(currentNumber);
          currentNumber = "";
        }
        tokens.add(char);
      } else {
        currentNumber += char;
      }
    }
    if (currentNumber.isNotEmpty) {
      tokens.add(currentNumber);
    }
    return tokens;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1C1C1C),
        colorScheme: const ColorScheme.dark(
          primary: Colors.orange,
          secondary: Colors.grey,
        ),
      ),
      home: const CalculatorScreen(),
    );
  }
}

// ---------------------------------------------------------
// 2. BAGIAN UI (Standard Calculator)
// ---------------------------------------------------------
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  @override
  Widget build(BuildContext context) {
    // Mengakses state provider
    final calcLogic = context.watch<CalculatorLogic>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER SEDERHANA ---
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Calculator",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),

            // --- DISPLAY SCREEN ---
            Expanded(
              flex: 1,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // History (kecil di atas)
                    Text(
                      calcLogic.history,
                      style: const TextStyle(fontSize: 24, color: Colors.grey),
                    ),
                    const SizedBox(height: 10),
                    // Display Utama (besar)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        calcLogic.display,
                        style: const TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Divider(color: Colors.grey, thickness: 0.2),

            // --- KEYPAD AREA ---
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    // Baris 1
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildButton(
                            context,
                            "C",
                            color: const Color(0xFFD4D4D2),
                            textColor: Colors.black,
                            onTap: () => calcLogic.clear(),
                          ),
                          _buildButton(
                            context,
                            "DEL",
                            color: const Color(0xFFD4D4D2),
                            textColor: Colors.black,
                            icon: Icons.backspace_outlined,
                            onTap: () => calcLogic.delete(),
                          ),
                          _buildButton(
                            context,
                            "%",
                            color: const Color(0xFFD4D4D2),
                            textColor: Colors.black,
                          ), // Dummy placeholder
                          _buildButton(
                            context,
                            "/",
                            color: Colors.orange,
                            onTap: () => calcLogic.input('/'),
                          ),
                        ],
                      ),
                    ),

                    // Baris 2
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildButton(context, "7"),
                          _buildButton(context, "8"),
                          _buildButton(context, "9"),
                          _buildButton(
                            context,
                            "x",
                            color: Colors.orange,
                            onTap: () => calcLogic.input('x'),
                          ),
                        ],
                      ),
                    ),

                    // Baris 3
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildButton(context, "4"),
                          _buildButton(context, "5"),
                          _buildButton(context, "6"),
                          _buildButton(
                            context,
                            "-",
                            color: Colors.orange,
                            onTap: () => calcLogic.input('-'),
                          ),
                        ],
                      ),
                    ),

                    // Baris 4
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildButton(context, "1"),
                          _buildButton(context, "2"),
                          _buildButton(context, "3"),
                          _buildButton(
                            context,
                            "+",
                            color: Colors.orange,
                            onTap: () => calcLogic.input('+'),
                          ),
                        ],
                      ),
                    ),

                    // Baris 5
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Tombol 0 lebih lebar
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF505050),
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 18,
                                  ),
                                ),
                                onPressed: () => calcLogic.input('0'),
                                child: const Text(
                                  "0",
                                  style: TextStyle(
                                    fontSize: 28,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          _buildButton(context, "."),
                          _buildButton(
                            context,
                            "=",
                            color: Colors.orange,
                            onTap: () => calcLogic.calculate(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget Button
  Widget _buildButton(
    BuildContext context,
    String text, {
    Color? color,
    Color textColor = Colors.white,
    IconData? icon,
    VoidCallback? onTap,
  }) {
    final action =
        onTap ??
        () {
          context.read<CalculatorLogic>().input(text);
        };

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Container(
          decoration: BoxDecoration(
            boxShadow: [
              // ignore: deprecated_member_use
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 5,
                offset: const Offset(2, 2),
              ),
            ],
            shape: BoxShape.circle,
          ),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color ?? const Color(0xFF505050),
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(16),
              elevation: 0,
            ),
            onPressed: action,
            child: icon != null
                ? Icon(icon, color: textColor, size: 24)
                : Text(
                    text,
                    style: TextStyle(
                      fontSize: 28,
                      color: textColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
