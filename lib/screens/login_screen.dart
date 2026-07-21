import 'package:flutter/material.dart';
import 'package:rive/rive.dart';
import 'dart:async'; // Para el temporizador

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Control para mostrar u ocultar la contraseña
  bool _obscureText = true;

  // Cerebro de la animación
  StateMachineController? _controller;

  // State Machine Input
  SMIBool? _isChecking;
  SMIBool? _isHandsUp;
  SMITrigger? _trigSuccess;
  SMITrigger? _trigFail;

  // Variable para recorrer la mirada
  SMINumber? _numLook;

  // Timer para detener la mirada al dejar de escribir
  Timer? _typingDebounce;

  // Crear variables para focusNode
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Agregar listeners a los focusNodes
    _emailFocus.addListener(() {
      if (_emailFocus.hasFocus) {
        // Verifica que no sea nulo
        if (_isHandsUp != null) {
          // Manos abajo en el email
          _isHandsUp!.change(false);
          // Mirada neutral
          _numLook?.value = 50;
        }
      }
    });
    
    _passwordFocus.addListener(() {
      // Manos arriba en el password
      _isHandsUp?.change(_passwordFocus.hasFocus);
    });
  }

  @override
  void dispose() {
    // Eliminar listeners de los focusNodes
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _typingDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Para obtener el tamaño de la pantalla
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              SizedBox(
                width: size.width,
                height: 200,
                child: RiveAnimation.asset(
                  'animated_login_bear.riv',
                  stateMachines: const ['Login Machine'],
                  // Al iniciar la animación
                  onInit: (artboard) {
                    _controller = StateMachineController.fromArtboard(
                        artboard, 'Login Machine');
                    if (_controller == null) return;
                    artboard.addController(_controller!);
                    
                    // Vincular variables
                    _isChecking = _controller?.findSMI('isChecking');
                    _isHandsUp = _controller?.findSMI('isHandsUp');
                    _trigSuccess = _controller?.findSMI('trigSuccess');
                    _trigFail = _controller?.findSMI('trigFail');
                    
                    // Vincular la variable de mirada
                    _numLook = _controller?.findSMI('numLook');
                  },
                ),
              ),
              // Para separar los elementos de la pantalla
              const SizedBox(height: 10),
              TextField(
                // Foco en el email
                focusNode: _emailFocus,
                onChanged: (value) {
                  // Si isChecking es nulo
                  if (_isChecking == null) return;
                  _isChecking!.change(true);
                  
                  // Ajustar límites de 0 a 100, 80 es la medida de calibración
                  final look = (value.length / 80 * 100).clamp(0.0, 100.0);
                  _numLook?.value = look;

                  _typingDebounce?.cancel();

                  _typingDebounce = Timer(const Duration(seconds: 3), () {
                    if (!mounted) return;
                    _isChecking?.change(false);
                  });
                },
                // Para mostrar un tipo de teclado especifico
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'your@email.com',
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                // Foco en la contraseña
                focusNode: _passwordFocus,
                onChanged: (value) {
                  if (_isHandsUp == null) return;
                  _isHandsUp!.change(true);
                },
                obscureText: _obscureText,
                decoration: InputDecoration(
                  hintText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () {
                      // Refrescar el ícono
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                    icon: Icon(_obscureText
                        ? Icons.visibility
                        : Icons.visibility_off),
                  ),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}