import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:logger/logger.dart';
import 'package:wisata_candi_drewww/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInScreen extends StatefulWidget {
  SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  // TODO : 1. Deklarasikan Variabel
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _errorText = '';
  bool _obscurePassword = true;
  bool _isSigningIn = false;
  final Logger _logger = Logger();

  Future<Map<String, String>> _retrieveAndDecryptDataFromPrefs(
    SharedPreferences prefs,
  ) async {
    final encryptedUsername = prefs.getString('username');
    final encryptedPassword = prefs.getString('password');
    final keyString = prefs.getString('key');
    final ivString = prefs.getString('iv');
    if (encryptedUsername == null ||
        encryptedPassword == null ||
        keyString == null ||
        ivString == null ||
        encryptedUsername.isEmpty ||
        encryptedPassword.isEmpty ||
        keyString.isEmpty ||
        ivString.isEmpty) {
      return {};
    }

    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key.fromBase64(keyString)),
    );
    final iv = encrypt.IV.fromBase64(ivString);
    return {
      'username': encrypter.decrypt64(encryptedUsername, iv: iv),
      'password': encrypter.decrypt64(encryptedPassword, iv: iv),
    };
  }

  void _signIn() async {
    final String enteredUsername = _usernameController.text.trim();
    final String enteredPassword = _passwordController.text.trim();

    if (enteredUsername.isEmpty || enteredPassword.isEmpty) {
      setState(() {
        _errorText = 'Nama pengguna dan kata sandi harus diisi.';
      });
      return;
    }

    setState(() {
      _errorText = '';
      _isSigningIn = true;
    });

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final data = await _retrieveAndDecryptDataFromPrefs(prefs);
      if (data.isEmpty) {
        if (!mounted) return;
        setState(
          () => _errorText =
              'Pengguna belum terdaftar. Silakan daftar terlebih dahulu.',
        );
        return;
      }

      final savedUsername = data['username'];
      final savedPassword = data['password'];

      if (enteredUsername == savedUsername &&
          enteredPassword == savedPassword) {
        await prefs.setBool('isSignedIn', true);
        if (!mounted) return;
        _logger.i('Sign in succeeded');
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      } else {
        if (!mounted) return;
        setState(() => _errorText = 'Nama pengguna atau kata sandi salah.');
      }
    } catch (error, stackTrace) {
      _logger.e(
        'Could not verify credentials',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(
          () => _errorText =
              'Data akun tidak dapat dibaca. Silakan daftar ulang.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // TODO 2. Pasang Appbar
      appBar: AppBar(title: Text('Sign In')),
      //TODO 3: Pasang Body
      body: Center(
        child: Padding(
          padding: EdgeInsetsGeometry.all(16.0),
          child: Column(
            // TODO 4. AturmainAxisAlignment dan crossAxisAlignment
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              //TODO 5. PasangTextFormField Nama Pengguna
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Pengguna',
                  border: OutlineInputBorder(),
                ),
              ),

              //TODO 6. Pasang TextFormField Password
              SizedBox(height: 20),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Kata Sandi',
                  errorText: _errorText.isNotEmpty ? _errorText : null,
                  border: OutlineInputBorder(),
                  suffix: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
              ),
              //TODO 7. Pasang ElevatedButton Sign In
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSigningIn ? null : _signIn,
                child: Text(_isSigningIn ? 'Memeriksa...' : 'Sign In'),
              ),
              //TODO 8. Pasang TextButton Sign Up
              SizedBox(height: 10),
              RichText(
                text: TextSpan(
                  text: 'Belum punya akun? ',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.deepPurple,
                  ),
                  children: [
                    TextSpan(
                      text: 'Daftar di sini.',
                      style: const TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.pushNamed(context, '/signup');
                        },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
