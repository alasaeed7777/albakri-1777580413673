```dart
import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ø­Ø§Ø³Ø¨Ù',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1E88E5),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  String _expression = '';
  double _firstOperand = 0;
  String _operator = '';
  bool _waitingForSecondOperand = false;

  void _inputDigit(String digit) {
    if (_waitingForSecondOperand) {
      setState(() {
        _display = digit;
        _waitingForSecondOperand = false;
      });
    } else {
      setState(() {
        _display = _display == '0' ? digit : _display + digit;
      });
    }
  }

  void _inputDecimal() {
    if (_waitingForSecondOperand) {
      setState(() {
        _display = '0.';
        _waitingForSecondOperand = false;
      });
      return;
    }
    if (!_display.contains('.')) {
      setState(() {
        _display += '.';
      });
    }
  }

  void _performOperation(String operator) {
    final double currentValue = double.parse(_display);
    if (_operator.isNotEmpty && !_waitingForSecondOperand) {
      _calculate();
    } else {
      _firstOperand = currentValue;
    }
    setState(() {
      _operator = operator;
      _expression = '$_firstOperand $_operator';
      _waitingForSecondOperand = true;
    });
  }

  void _calculate() {
    final double secondOperand = double.parse(_display);
    double result = 0;
    switch (_operator) {
      case '+':
        result = _firstOperand + secondOperand;
        break;
      case '-':
        result = _firstOperand - secondOperand;
        break;
      case 'Ã':
        result = _firstOperand * secondOperand;
        break;
      case 'Ã·':
        result = secondOperand != 0 ? _firstOperand / secondOperand : double.nan;
        break;
      case '%':
        result = _firstOperand * (secondOperand / 100);
        break;
      default:
        return;
    }
    setState(() {
      if (result.isNaN || result.isInfinite) {
        _display = 'Ø®Ø·Ø£';
        _expression = '';
      } else {
        _display = result == result.floorToDouble() ? result.toInt().toString() : result.toStringAsFixed(2);
        _expression = '$_firstOperand $_operator $secondOperand =';
      }
      _operator = '';
      _waitingForSecondOperand = true;
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _expression = '';
      _firstOperand = 0;
      _operator = '';
      _waitingForSecondOperand = false;
    });
  }

  void _delete() {
    if (_display.length > 1) {
      setState(() {
        _display = _display.substring(0, _display.length - 1);
      });
    } else {
      setState(() {
        _display = '0';
      });
    }
  }

  void _toggleSign() {
    if (_display != '0') {
      setState(() {
        _display = _display.startsWith('-') ? _display.substring(1) : '-$_display';
      });
    }
  }

  void _percentage() {
    final double value = double.parse(_display);
    setState(() {
      _display = (value / 100).toString();
      if (_display.endsWith('.0')) {
        _display = _display.substring(0, _display.length - 2);
      }
    });
  }

  void _squareRoot() {
    final double value = double.parse(_display);
    if (value < 0) {
      setState(() {
        _display = 'Ø®Ø·Ø£';
      });
      return;
    }
    final double result = sqrt(value);
    setState(() {
      _display = result == result.floorToDouble() ? result.toInt().toString() : result.toStringAsFixed(2);
      _expression = 'â($_display)';
    });
  }

  void _square() {
    final double value = double.parse(_display);
    final double result = value * value;
    setState(() {
      _display = result == result.floorToDouble() ? result.toInt().toString() : result.toStringAsFixed(2);
      _expression = '($value)Â²';
    });
  }

  void _reciprocal() {
    final double value = double.parse(_display);
    if (value == 0) {
      setState(() {
        _display = 'Ø®Ø·Ø£';
      });
      return;
    }
    final double result = 1 / value;
    setState(() {
      _display = result == result.floorToDouble() ? result.toInt().toString() : result.toStringAsFixed(2);
      _expression = '1/($value)';
    });
  }

  Widget _buildButton(String text, {Color? color, double flex = 1}) {
    return Expanded(
      flex: flex.round(),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          onPressed: () {
            switch (text) {
              case 'C':
                _clear();
                break;
              case 'â«':
                _delete();
                break;
              case 'Â±':
                _toggleSign();
                break;
              case '%':
                _percentage();
                break;
              case 'â':
                _squareRoot();
                break;
              case 'xÂ²':
                _square();
                break;
              case '1/x':
                _reciprocal();
                break;
              case '+':
              case '-':
              case 'Ã':
              case 'Ã·':
                _performOperation(text);
                break;
              case '=':
                _calculate();
                break;
              case '.':
                _inputDecimal();
                break;
              default:
                _inputDigit(text);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: color != null ? Colors.white : Theme.of(context).colorScheme.onSurface,
            padding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: color != null ? Colors.white : null,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Display area
            Expanded(
              flex: 2,
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _expression,
                      style: TextStyle(
                        fontSize: 20,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _display,
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Button grid
            Expanded(
              flex: 4,
              child: Column(
                children: [
                  // Row 1: Advanced functions
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('C', color: Colors.red.shade400),
                        _buildButton('â«', color: Colors.orange.shade400),
                        _buildButton('%', color: Colors.blueGrey.shade300),
                        _buildButton('Ã·', color: Theme.of(context).colorScheme.primary),
                      ],
                    ),
                  ),
                  // Row 2
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('7'),
                        _buildButton('8'),
                        _buildButton('9'),
                        _buildButton('Ã', color: Theme.of(context).colorScheme.primary),
                      ],
                    ),
                  ),
                  // Row 3
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('4'),
                        _buildButton('5'),
                        _buildButton('6'),
                        _buildButton('-', color: Theme.of(context).colorScheme.primary),
                      ],
                    ),
                  ),
                  // Row 4
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('1'),
                        _buildButton('2'),
                        _buildButton('3'),
                        _buildButton('+', color: Theme.of(context).colorScheme.primary),
                      ],
                    ),
                  ),
                  // Row 5
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('Â±'),
                        _buildButton('0'),
                        _buildButton('.'),
                        _buildButton('=', color: Theme.of(context).colorScheme.primary),
                      ],
                    ),
                  ),
                  // Row 6: Extra scientific buttons
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('â'),
                        _buildButton('xÂ²'),
                        _buildButton('1/x'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```