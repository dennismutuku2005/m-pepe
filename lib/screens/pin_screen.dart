import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/pin_service.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

class PinScreen extends StatefulWidget {
  final bool isCreating;
  const PinScreen({super.key, this.isCreating = false});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _pin = '';
  String _confirmPin = '';
  bool _confirming = false;
  String _items = '';

  void _onKeyPress(String val) {
    if (_pin.length < 4) {
      setState(() {
        _pin += val;
      });
      
      if (_pin.length == 4) {
        _onSubmit();
      }
    }
  }

  void _onDelete() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
      });
    }
  }

  void _onSubmit() {
    final pinService = Provider.of<PinService>(context, listen: false);

    if (widget.isCreating) {
      if (!_confirming) {
        // Switch to confirm mode
        setState(() {
          _confirmPin = _pin;
          _pin = '';
          _confirming = true;
        });
      } else {
        // Check match
        if (_pin == _confirmPin) {
          pinService.setPin(_pin);
          // Navigate home
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
        } else {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("PINs do not match. Try again.")));
           setState(() {
             _pin = '';
             _confirmPin = '';
             _confirming = false;
           });
        }
      }
    } else {
      // Verifying
      if (pinService.verifyPin(_pin)) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Incorrect PIN")));
        setState(() {
          _pin = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String title = widget.isCreating 
      ? (_confirming ? "Confirm PIN" : "Create a PIN") 
      : "Enter PIN";
    String subtitle = widget.isCreating 
       ? "Secure your M-Pepe data."
       : "Welcome back, Dennis!";

    return Scaffold(
      backgroundColor: AppTheme.primaryGreen,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Icon(Icons.lock_outline, size: 80, color: Colors.white.withOpacity(0.9)),
            const SizedBox(height: 24),
            Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(subtitle, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 48),
            
            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: index < _pin.length ? Colors.white : Colors.white24,
                    shape: BoxShape.circle,
                  ),
                );
              }),
            ),
            
            const Spacer(),
            
            // Keypad
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  _buildRow(['1', '2', '3']),
                  const SizedBox(height: 24),
                  _buildRow(['4', '5', '6']),
                   const SizedBox(height: 24),
                  _buildRow(['7', '8', '9']),
                   const SizedBox(height: 24),
                  _buildRow(['', '0', 'del']),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((k) {
        if (k.isEmpty) return const SizedBox(width: 80, height: 80);
        if (k == 'del') {
          return IconButton(
            onPressed: _onDelete,
            icon: const Icon(Icons.backspace_outlined, color: Colors.black54),
            iconSize: 28,
          );
        }
        return GestureDetactorWrapper(
          onTap: () => _onKeyPress(k),
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(k, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)),
          ),
        );
      }).toList(),
    );
  }
}

class GestureDetactorWrapper extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  const GestureDetactorWrapper({super.key, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(40),
      child: child,
    );
  }
}
