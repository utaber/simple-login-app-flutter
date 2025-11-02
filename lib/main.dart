// import 'package:flutter/material.dart';

// void main() => runApp(const MyApp());

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Simple Mobile Porgramming',
//       home: Scaffold(
//         appBar: AppBar(title: const Text('Secure Login App')),
//         body: const LoginPage(),
//       ),
//     );
//   }
// }

// class LoginPage extends StatelessWidget {
//   const LoginPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final usernameController = TextEditingController();
//     final passwordController = TextEditingController();

//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           TextField(controller: usernameController, decoration: const InputDecoration(labelText: 'Username')),
//           TextField(controller: passwordController, decoration: const InputDecoration(labelText: 'Password')),
//           const SizedBox(height: 20),
          
//           ElevatedButton(
//             onPressed: () {
//               final username = usernameController.text;
//               final password = passwordController.text;

//               if (username == 'admin' && password == '1234') {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Login successful!')),
//                 );
//               } else {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Invalid credentials!')),
//                 );
//               }
//             },
//             child: const Text('Login'),
//           ),
//         ],
//       ),
//     );
//   }
// }



// import 'package:flutter/material.dart';

// void main() => runApp(const MyApp());

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Secure Login App',
//       home: Scaffold(
//         appBar: AppBar(title: const Text('Secure Login App')),
//         body: const LoginPage(),
//       ),
//     );
//   }
// }

// class LoginPage extends StatelessWidget {
//   const LoginPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final usernameController = TextEditingController();
//     final passwordController = TextEditingController();

//     return Padding(
//       padding: const EdgeInsets.all(20),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           TextField(
//             controller: usernameController,
//             decoration: const InputDecoration(labelText: 'Username'),
//           ),
//           TextField(
//             controller: passwordController,
//             decoration: const InputDecoration(labelText: 'Password'),
//           ),
//           const SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: () {
//               final username = usernameController.text;
//               final password = passwordController.text;
//               debugPrint('Username: $username, Password: $password');
//             },
//             child: const Text('Login'),
//           ),
//         ],
//       ),
//     );
//   }
// }


// 

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secure Login App',
      home: Scaffold(
        appBar: AppBar(title: const Text('Secure Login App')),
        body: const LoginPage(),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // SSL Pinning Setup
  Future<http.Client> _createPinnedClient() async {
    SecurityContext context = SecurityContext(withTrustedRoots: false);

    // Load sertifikat dari folder assets
    final sslCert = await rootBundle.load('assets/certs/reqres_in.pem');
    context.setTrustedCertificatesBytes(sslCert.buffer.asUint8List());

    final httpClient = HttpClient(context: context);
    return IOClient(httpClient);
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Email dan password tidak boleh kosong');
      return;
    }

    final headers = {
      'Content-Type': 'application/json',
      'x-api-key': 'reqres-free-v1',
    };

    try {
      final client = await _createPinnedClient();

      final response = await client.post(
        Uri.parse('https://reqres.in/api/login'),
        headers: headers,
        body: json.encode({'email': email, 'password': password}),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['token'] != null) {
        _showMessage('Login Berhasil! Token: ${data['token']}');
      } else if (data is Map && data['error'] != null) {
        _showMessage('Login Gagal: ${data['error']}');
      } else {
        _showMessage('Login Gagal (status: ${response.statusCode})');
      }
    } catch (e) {
      print('Exception during login: $e');
      _showMessage('Terjadi kesalahan: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: 'Email'),
            inputFormatters: [LengthLimitingTextInputFormatter(50)],
          ),
          TextField(
            controller: _passwordController,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
            inputFormatters: [LengthLimitingTextInputFormatter(50)],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _login,
            child: const Text('Login'),
          ),
          const SizedBox(height: 40),
          const Text(
            'Developed by: RIDHO ILHAMRULLAH',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}