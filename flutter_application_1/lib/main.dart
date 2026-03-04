import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage>
    with TickerProviderStateMixin {
  String _currentInput = '0';
  String _expression = '';
  double _firstOperand = 0;
  String _operator = '';
  bool _waitingForSecond = false;
  bool _justCalculated = false;
  String _activeOperator = '';

  late AnimationController _resultAnimController;
  late Animation<double> _resultScaleAnim;

  @override
  void initState() {
    super.initState();
    _resultAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _resultScaleAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _resultAnimController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _resultAnimController.dispose();
    super.dispose();
  }

  void _playResultAnim() {
    _resultAnimController.forward().then(
      (_) => _resultAnimController.reverse(),
    );
  }

  void _onButtonPressed(String value) {
    HapticFeedback.lightImpact();
    setState(() {
      if (value == 'AC') {
        _currentInput = '0';
        _expression = '';
        _firstOperand = 0;
        _operator = '';
        _waitingForSecond = false;
        _justCalculated = false;
        _activeOperator = '';
      } else if (value == '⌫') {
        if (_currentInput.length > 1) {
          _currentInput = _currentInput.substring(0, _currentInput.length - 1);
          if (_currentInput == '-') _currentInput = '0';
        } else {
          _currentInput = '0';
        }
      } else if (value == '+/-') {
        if (_currentInput != '0') {
          _currentInput = _currentInput.startsWith('-')
              ? _currentInput.substring(1)
              : '-$_currentInput';
        }
      } else if (value == '%') {
        double v = double.tryParse(_currentInput) ?? 0;
        _currentInput = _operator.isNotEmpty
            ? _formatNum(_firstOperand * v / 100)
            : _formatNum(v / 100);
        _waitingForSecond = false;
      } else if (value == ',' || value == '.') {
        if (_waitingForSecond) {
          _currentInput = '0.';
          _waitingForSecond = false;
        } else if (!_currentInput.contains('.')) {
          _currentInput = '$_currentInput.';
        }
        _justCalculated = false;
      } else if (['+', '-', '×', '÷'].contains(value)) {
        if (_operator.isNotEmpty && !_waitingForSecond) {
          double second = double.tryParse(_currentInput) ?? 0;
          double result = _calculate(_firstOperand, _operator, second);
          _currentInput = _formatNum(result);
          _firstOperand = result;
        } else {
          _firstOperand = double.tryParse(_currentInput) ?? 0;
        }
        _operator = value;
        _activeOperator = value;
        _waitingForSecond = true;
        _justCalculated = false;
        _expression = '${_formatNum(_firstOperand)} $value';
      } else if (value == '=') {
        if (_operator.isNotEmpty) {
          double second = double.tryParse(_currentInput) ?? 0;
          _expression =
              '${_formatNum(_firstOperand)} $_operator ${_formatNum(second)} =';
          double result = _calculate(_firstOperand, _operator, second);
          _currentInput = _formatNum(result);
          _operator = '';
          _activeOperator = '';
          _waitingForSecond = false;
          _justCalculated = true;
          _playResultAnim();
        }
      } else {
        if (_justCalculated) {
          _currentInput = value;
          _expression = '';
          _justCalculated = false;
          _activeOperator = '';
        } else if (_waitingForSecond) {
          _currentInput = value;
          _waitingForSecond = false;
        } else {
          if (_currentInput == '0') {
            _currentInput = value;
          } else if (_currentInput.length < 12) {
            _currentInput = '$_currentInput$value';
          }
        }
      }
    });
  }

  double _calculate(double a, String op, double b) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b != 0 ? a / b : 0;
      default:
        return b;
    }
  }

  String _formatNum(double value) {
    if (value == value.truncateToDouble() && value.abs() < 1e12) {
      return value.toInt().toString();
    }
    String s = value.toStringAsFixed(9);
    s = s.replaceAll(RegExp(r'0+$'), '');
    s = s.replaceAll(RegExp(r'\.$'), '');
    return s;
  }

  double get _displayFontSize {
    int len = _currentInput.length;
    if (len <= 6) return 72;
    if (len <= 9) return 54;
    if (len <= 12) return 40;
    return 30;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _expression.isEmpty
                          ? const SizedBox(height: 32, key: ValueKey('empty'))
                          : Text(
                              _expression,
                              key: ValueKey(_expression),
                              style: const TextStyle(
                                color: Color(0xFF8E8E93),
                                fontSize: 26,
                                fontWeight: FontWeight.w300,
                                letterSpacing: 0.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                            ),
                    ),
                    const SizedBox(height: 2),
                    ScaleTransition(
                      scale: _resultScaleAnim,
                      alignment: Alignment.centerRight,
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 100),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: _displayFontSize,
                          fontWeight: FontWeight.w200,
                          letterSpacing: -1.5,
                          height: 1.0,
                        ),
                        child: Text(
                          _currentInput,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              color: Colors.white.withOpacity(0.07),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Column(
                  children: [
                    _buildRow(['AC', '+/-', '%', '÷']),
                    const SizedBox(height: 10),
                    _buildRow(['7', '8', '9', '×']),
                    const SizedBox(height: 10),
                    _buildRow(['4', '5', '6', '-']),
                    const SizedBox(height: 10),
                    _buildRow(['1', '2', '3', '+']),
                    const SizedBox(height: 10),
                    _buildRow(['⌫', '0', ',', '=']),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(List<String> buttons) {
    return Expanded(
      child: Row(
        children: buttons.asMap().entries.map((e) {
          final btn = e.value;
          final idx = e.key;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: idx == 0 ? 0 : 8),
              child: _CalcButton(
                label: btn,
                type: _getType(btn),
                isActive: _activeOperator == btn,
                onTap: () => _onButtonPressed(btn),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  _ButtonType _getType(String label) {
    if (['+', '-', '×', '÷', '='].contains(label)) return _ButtonType.operator;
    if (['AC', '+/-', '%'].contains(label)) return _ButtonType.function;
    return _ButtonType.digit;
  }
}

enum _ButtonType { digit, operator, function }

class _CalcButton extends StatefulWidget {
  final String label;
  final _ButtonType type;
  final bool isActive;
  final VoidCallback onTap;

  const _CalcButton({
    required this.label,
    required this.type,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<_CalcButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressCtrl;
  late Animation<double> _pressAnim;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 70),
    );
    _pressAnim = Tween<double>(
      begin: 1.0,
      end: 0.86,
    ).animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  Color get _bg {
    switch (widget.type) {
      case _ButtonType.operator:
        return widget.isActive
            ? const Color(0xFFFFF3E0)
            : const Color(0xFFFF9500);
      case _ButtonType.function:
        return const Color(0xFF48484A);
      case _ButtonType.digit:
        return const Color(0xFF2C2C2E);
    }
  }

  Color get _fg {
    if (widget.type == _ButtonType.operator && widget.isActive) {
      return const Color(0xFFFF9500);
    }
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressCtrl.forward(),
      onTapUp: (_) {
        _pressCtrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _pressCtrl.reverse(),
      child: ScaleTransition(
        scale: _pressAnim,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: _bg,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.type == _ButtonType.operator
                    ? const Color(0xFFFF9500).withOpacity(0.30)
                    : Colors.black.withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(child: _buildLabel()),
        ),
      ),
    );
  }

  Widget _buildLabel() {
    if (widget.label == '⌫') {
      return Icon(Icons.backspace_outlined, color: _fg, size: 22);
    }
    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 150),
      style: TextStyle(
        color: _fg,
        fontSize: widget.type == _ButtonType.function ? 20 : 24,
        fontWeight: widget.type == _ButtonType.digit
            ? FontWeight.w300
            : FontWeight.w400,
      ),
      child: Text(widget.label),
    );
  }
}
